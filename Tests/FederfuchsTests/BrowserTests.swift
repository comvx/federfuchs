import AppKit
import ApplicationServices
import Testing
@testable import Federfuchs

/// A browser-shaped Apple event receiver in the test process. Use the real
/// descriptor format and reply handling without touching any personal tabs.
nonisolated private final class BrowserFixture: NSObject {
    typealias D = NSAppleEventDescriptor
    var chrome = true
    var tabClass: OSType { chrome ? 0x43725462 : 0x62546162 }
    var urlProperty: OSType { chrome ? 0x55524C20 : 0x7055524C }
    var tabs = [
        ["https://www.youtube.com/watch?v=a", "https://example.org", "https://youtu.be/b", "https://studio.youtube.com/"],
        ["https://music.youtube.com", "https://m.youtube.com/shorts/c", "https://youtube.com.example.org"]
    ]
    var closed: [String] = []
    var invalid = false
    var vanishingTab: String?

    @objc func receive(_ event: D, withReplyEvent reply: D) {
        do {
            let response = try handle(event.eventID, try #require(event.paramDescriptor(forKeyword: AEKeyword(keyDirectObject))))
            reply.setParam(response, forKeyword: AEKeyword(keyDirectObject))
        } catch let BrowserTabs.Error.eventFailed(code) {
            reply.setParam(D(int32: code), forKeyword: AEKeyword(keyErrorNumber))
        } catch {
            invalid = true
            reply.setParam(D(int32: -1700), forKeyword: AEKeyword(keyErrorNumber))
        }
    }

    private func index(_ object: D) throws -> Int {
        let key = try #require(object.forKeyword(AEKeyword(keyAEKeyData)))
        if key.descriptorType == typeUnicodeText || key.descriptorType == typeUTF8Text {
            let string = try #require(key.stringValue)
            return try #require(Int(string.dropFirst(3))) - 1
        }
        return Int(key.int32Value) - 1
    }

    private func parent(_ object: D) throws -> D {
        try #require(object.forKeyword(AEKeyword(keyAEContainer)))
    }

    private func list(_ query: D, count: Int) throws -> D {
        let elements = D.list()
        let kind = try #require(query.forKeyword(AEKeyword(keyAEDesiredClass))).typeCodeValue
        for i in 0..<count {
            let number = i + 1
            let record = D.record()
            record.setDescriptor(try #require(query.forKeyword(AEKeyword(keyAEDesiredClass))),
                                 forKeyword: AEKeyword(keyAEDesiredClass))
            record.setDescriptor(try parent(query), forKeyword: AEKeyword(keyAEContainer))
            let form = chrome || kind == cWindow ? formUniqueID : formAbsolutePosition
            record.setDescriptor(D(enumCode: OSType(form)), forKeyword: AEKeyword(keyAEKeyForm))
            let id = chrome ? D(string: "id-\(number)") : D(int32: Int32(number))
            record.setDescriptor(id, forKeyword: AEKeyword(keyAEKeyData))
            let spec = try #require(record.coerce(toDescriptorType: DescType(typeObjectSpecifier)))
            elements.insert(spec, at: number)
        }
        return elements
    }

    func handle(_ command: AEEventID, _ object: D) throws -> D {
        let kind = try #require(object.forKeyword(AEKeyword(keyAEDesiredClass))).typeCodeValue
        if command == kAEClose {
            try #require(kind == tabClass)
            let w = try index(parent(object)), t = try index(object)
            try #require(tabs.indices.contains(w) && tabs[w].indices.contains(t))
            closed.append(tabs[w].remove(at: t))
            return .null()
        }
        try #require(command == kAEGetData)
        if kind == cWindow { return try list(object, count: tabs.count) }
        if kind == tabClass { return try list(object, count: tabs[index(parent(object))].count) }
        try #require(kind == cProperty)
        let property = try #require(object.forKeyword(AEKeyword(keyAEKeyData))).typeCodeValue
        if property == 0x70626E64 {
            if chrome {
                let bytes = [Int16(100), 50, 900, 1250].withUnsafeBytes { Data($0) }
                return try #require(D(descriptorType: DescType(typeQDRectangle), data: bytes))
            }
            let rect = D.list()
            for (i, coordinate) in [50, 100, 1250, 900].enumerated() {
                rect.insert(D(int32: Int32(coordinate)), at: i + 1)
            }
            return rect
        }
        try #require(property == urlProperty)
        let tab = try parent(object)
        let url = try tabs[index(parent(tab))][index(tab)]
        if url == vanishingTab { throw BrowserTabs.Error.eventFailed(Int32(errAENoSuchObject)) }
        return D(string: url)
    }
}

@Test func realAppleEventsAddressOnlyVideoTabsInTestProcess() async throws {
    let manager = NSAppleEventManager.shared()
    let fixture = BrowserFixture()
    for id in [kAEGetData, kAEClose] {
        manager.setEventHandler(fixture, andSelector: #selector(BrowserFixture.receive(_:withReplyEvent:)),
                                forEventClass: AEEventClass(kAECoreSuite), andEventID: AEEventID(id))
    }
    defer {
        for id in [kAEGetData, kAEClose] {
            manager.removeEventHandler(forEventClass: AEEventClass(kAECoreSuite), andEventID: AEEventID(id))
        }
    }
    let initial = fixture.tabs
    for browser in VideoBrowser.allCases {
        fixture.tabs = initial
        fixture.chrome = browser == .chrome
        fixture.closed.removeAll()
        var visits = 0
        let visit = TabVisit(approach: { tab in
            #expect(tab.windowBounds == CGRect(x: 50, y: 100, width: 1200, height: 800))
            #expect(tab.browser == browser)
            #expect(fixture.closed.count == visits)
            visits += 1
        }, retreat: {
            #expect(fixture.closed.count == visits)
        })
        let client = BrowserTabs.live(browser: browser, address: .currentProcess())
        let count = try await client.closeMatchingTabs(pid: getpid(), visit: visit)
        #expect(count == 3)
        #expect(visits == 3)
        #expect(!fixture.invalid)
        #expect(fixture.tabs == [["https://example.org", "https://studio.youtube.com/"],
                                 ["https://music.youtube.com", "https://youtube.com.example.org"]])
    }

    // Navigating away during the wind-up must cancel this tab's close.
    fixture.chrome = true
    fixture.tabs = [["https://www.youtube.com/watch?v=a"]]
    let client = BrowserTabs.live(browser: .chrome, address: .currentProcess())
    fixture.closed.removeAll()
    let visit = TabVisit(approach: { _ in fixture.tabs[0][0] = "https://example.org/" })
    let count = try await client.closeMatchingTabs(pid: 0, visit: visit)
    #expect(count == 0)
    #expect(fixture.closed.isEmpty)

    // Test empty windows, then a tab which vanishes during the strike.
    fixture.tabs = [[], []]
    let empty = try await client.closeMatchingTabs(pid: 0, visit: TabVisit())
    #expect(empty == 0)
    fixture.tabs = []
    let none = try await client.closeMatchingTabs(pid: 0, visit: TabVisit())
    #expect(none == 0)
    let missing = "https://youtube.com/disappeared"
    fixture.tabs = [["https://youtube.com/first", missing, "https://youtube.com/last"]]
    var retreats = 0
    let race = TabVisit(approach: { item in
        if item.index == 1 { fixture.vanishingTab = missing }
    }, retreat: { retreats += 1 })
    let partial = try await client.closeMatchingTabs(pid: 0, visit: race)
    #expect(partial == 2 && retreats == 3)
    #expect(fixture.closed == ["https://youtube.com/last", "https://youtube.com/first"])
    #expect(!fixture.invalid)
}

@Test func desktopContactCoordinatesMirrorExactly() {
    let point = CGPoint(x: -110, y: 425)
    for facing in [true, false] {
        let origin = ActorView.feet(atImpact: point, right: facing)
        let actual = CGPoint(x: origin.x + (facing ? 1 : -1) * (DesktopFox.impact.x - DesktopFox.pivot.x) * ActorView.scale,
                             y: origin.y + (DesktopFox.pivot.y - DesktopFox.impact.y) * ActorView.scale)
        #expect(actual == point)
    }
}
