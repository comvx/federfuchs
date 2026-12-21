import AppKit
import ApplicationServices
import FederfuchsKit

nonisolated struct TabLocation: Sendable {
    let browser: VideoBrowser
    let pid: pid_t
    let windowBounds: CGRect?
    let index: Int
    let tabCount: Int
    let frontWindow: Bool
}

nonisolated struct TabVisit: Sendable {
    var approach: @MainActor @Sendable (TabLocation) async -> Void = { _ in }
    var retreat: @MainActor @Sendable () async -> Void = {}
}

/// Only already-running processes are eligible. Targeting their PID never
/// launches a browser or reopens a window that has just closed.
nonisolated enum VideoBrowser: String, CaseIterable, Sendable {
    case chrome = "com.google.Chrome"
    case safari = "com.apple.Safari"

    var name: String { self == .chrome ? "Chrome" : "Safari" }

    // Application scripting dictionaries, tab class and URL property.
    var tabClass: OSType { self == .chrome ? 0x43725462 : 0x62546162 } // CrTb / bTab
    var urlProperty: OSType { self == .chrome ? 0x55524C20 : 0x7055524C } // URL_ / pURL

    struct Target: Sendable, Equatable {
        let browser: VideoBrowser
        let pid: pid_t
    }

    @MainActor static var running: [Target] {
        allCases.flatMap { browser in
            NSRunningApplication.runningApplications(withBundleIdentifier: browser.rawValue)
                .filter { $0.isFinishedLaunching && !$0.isTerminated }
                .map { Target(browser: browser, pid: $0.processIdentifier) }
        }
    }

    enum Permission: Sendable { case granted, needsConsent, denied, unavailable }

    /// Prompt only on an explicit user action. macOS can wait for a response,
    /// so permission checks run off the main thread.
    @concurrent static func permission(for target: Target, prompt: Bool) async -> Permission {
        let address = NSAppleEventDescriptor(processIdentifier: target.pid)
        switch AEDeterminePermissionToAutomateTarget(address.aeDesc, typeWildCard, typeWildCard, prompt) {
        case noErr: return .granted
        case OSStatus(errAEEventWouldRequireUserConsent): return .needsConsent
        case OSStatus(errAEEventNotPermitted): return .denied
        default: return .unavailable
        }
    }

    struct Result: Sendable {
        var closed = 0
        var missingPermission = false
        var failed = false
    }

    @concurrent static func closeYouTube(in targets: [Target], visit: TabVisit) async -> Result {
        var result = Result()
        for target in targets where !Task.isCancelled {
            let address = NSAppleEventDescriptor(processIdentifier: target.pid)
            let status = AEDeterminePermissionToAutomateTarget(address.aeDesc, typeWildCard, typeWildCard, false)
            if status == errAEEventWouldRequireUserConsent || status == errAEEventNotPermitted {
                result.missingPermission = true
                continue
            }
            guard status == noErr else { result.failed = true; continue }
            let client = BrowserTabs.live(browser: target.browser, address: address)
            do {
                result.closed += try await client.closeMatchingTabs(pid: target.pid, visit: visit)
            } catch {
                result.failed = true
            }
        }
        return result
    }
}

/// No browsing data is retained by the game. Only a count and the permission
/// status leave the background task. Tests provide a simulated event receiver.
nonisolated struct BrowserTabs {
    typealias Descriptor = NSAppleEventDescriptor
    enum Error: Swift.Error {
        case invalidReply, eventFailed(Int32)

        static func vanished(_ error: Swift.Error) -> Bool {
            let code: Int
            if case let Self.eventFailed(status) = error { code = Int(status) }
            else { code = (error as NSError).code }
            return code == errAEIllegalIndex || code == errAENoSuchObject
        }
    }
    let browser: VideoBrowser
    let send: (AEEventID, Descriptor) throws -> Descriptor

    static func live(browser: VideoBrowser, address: Descriptor) -> Self {
        Self(browser: browser) { command, object in
            let event = NSAppleEventDescriptor(eventClass: AEEventClass(kAECoreSuite), eventID: command,
                targetDescriptor: address, returnID: AEReturnID(kAutoGenerateReturnID),
                transactionID: AETransactionID(kAnyTransactionID))
            event.setParam(object, forKeyword: AEKeyword(keyDirectObject))
            var options: NSAppleEventDescriptor.SendOptions = [.waitForReply, .neverInteract, .dontRecord]
            options.insert(.init(rawValue: UInt(kAEDoNotPromptForUserConsent)))
            let reply = try event.sendEvent(options: options, timeout: 2)
            if let error = reply.paramDescriptor(forKeyword: AEKeyword(keyErrorNumber)), error.int32Value != 0 {
                throw BrowserTabs.Error.eventFailed(error.int32Value)
            }
            return reply.paramDescriptor(forKeyword: AEKeyword(keyDirectObject)) ?? .null()
        }
    }

    func closeMatchingTabs(pid: pid_t, visit: TabVisit) async throws -> Int {
        let windows = try objects(of: OSType(cWindow), in: .null())
        var count = 0
        for (windowIndex, window) in windows.enumerated().reversed() {
            try Task.checkCancellation()
            let tabs: [Descriptor]
            do { tabs = try objects(of: browser.tabClass, in: window) }
            catch where Error.vanished(error) { continue }
            // Safari addresses tabs by position. Close right-to-left so that
            // tabs not yet visited keep their index.
            var remaining = tabs.count
            for (index, tab) in tabs.enumerated().reversed() {
                try Task.checkCancellation()
                let property = try specifier(OSType(cProperty), in: tab, form: OSType(formPropertyID),
                                             key: Descriptor(typeCode: browser.urlProperty))
                let address: String?
                do { address = try send(AEEventID(kAEGetData), property).stringValue }
                catch where Error.vanished(error) { continue }
                guard let url = address, YouTubePage.matches(url) else { continue }
                let location = TabLocation(browser: browser, pid: pid, windowBounds: try? bounds(of: window),
                                           index: index, tabCount: remaining, frontWindow: windowIndex == 0)
                try Task.checkCancellation()
                await visit.approach(location)
                do {
                    // A click or a redirect during the animation can change a tab.
                    try Task.checkCancellation()
                    if try send(AEEventID(kAEGetData), property).stringValue == url {
                        try Task.checkCancellation()
                        _ = try send(AEEventID(kAEClose), tab)
                        count += 1
                        remaining -= 1
                    }
                } catch where Error.vanished(error) {
                    // The user closed this tab or window during the animation.
                    // Other Chrome IDs and earlier Safari positions remain eligible.
                } catch {
                    await visit.retreat()
                    throw error
                }
                await visit.retreat()
            }
        }
        return count
    }

    private func bounds(of window: Descriptor) throws -> CGRect? {
        let property = try specifier(OSType(cProperty), in: window, form: OSType(formPropertyID),
                                     key: Descriptor(typeCode: 0x70626E64)) // pbnd
        let reply = try send(AEEventID(kAEGetData), property)
        if reply.descriptorType == typeQDRectangle, reply.data.count == 8 {
            // QuickDraw rectangles store top, left, bottom, right.
            let r = reply.data.withUnsafeBytes { bytes in
                (0..<4).map { Int(bytes.loadUnaligned(fromByteOffset: 2 * $0, as: Int16.self)) }
            }
            guard r[3] > r[1], r[2] > r[0] else { return nil }
            return CGRect(x: r[1], y: r[0], width: r[3] - r[1], height: r[2] - r[0])
        }
        if reply.descriptorType == typeAEList, reply.numberOfItems == 4 {
            let r = (1...4).compactMap { reply.atIndex($0)?.int32Value }.map(Int.init)
            guard r.count == 4, r[2] > r[0], r[3] > r[1] else { return nil }
            return CGRect(x: r[0], y: r[1], width: r[2] - r[0], height: r[3] - r[1])
        }
        return nil
    }

    private func objects(of kind: OSType, in parent: Descriptor) throws -> [Descriptor] {
        guard let all = Descriptor(descriptorType: DescType(typeAbsoluteOrdinal),
                                   data: Descriptor(enumCode: OSType(kAEAll)).data) else { throw Error.invalidReply }
        let query = try specifier(kind, in: parent, form: OSType(formAbsolutePosition), key: all)
        let list = try send(AEEventID(kAEGetData), query)
        guard list.descriptorType == typeAEList else { throw Error.invalidReply }
        return try (0..<list.numberOfItems).map { i in
            guard let item = list.atIndex(i + 1), item.descriptorType == typeObjectSpecifier,
                  item.forKeyword(AEKeyword(keyAEDesiredClass))?.typeCodeValue == kind else { throw Error.invalidReply }
            return item
        }
    }

    private func specifier(_ kind: OSType, in parent: Descriptor, form: OSType, key: Descriptor) throws -> Descriptor {
        let record = Descriptor.record()
        record.setDescriptor(Descriptor(typeCode: kind), forKeyword: AEKeyword(keyAEDesiredClass))
        record.setDescriptor(parent, forKeyword: AEKeyword(keyAEContainer))
        record.setDescriptor(Descriptor(enumCode: form), forKeyword: AEKeyword(keyAEKeyForm))
        record.setDescriptor(key, forKeyword: AEKeyword(keyAEKeyData))
        guard let spec = record.coerce(toDescriptorType: DescType(typeObjectSpecifier)) else { throw Error.invalidReply }
        return spec
    }
}
