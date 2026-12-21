import Foundation
import Observation
import FederfuchsKit

/// Test and snapshot sessions have no route to the user's browsers.
struct BrowserAccess {
    var running: () -> [VideoBrowser.Target] = { [] }
    var close: ([VideoBrowser.Target], TabVisit) async -> VideoBrowser.Result = { _, _ in .init() }
    var authorize: (VideoBrowser.Target, Bool) async -> VideoBrowser.Permission = { _, _ in .unavailable }

    static let live = BrowserAccess(running: { VideoBrowser.running },
                                    close: { await VideoBrowser.closeYouTube(in: $0, visit: $1) },
                                    authorize: { await VideoBrowser.permission(for: $0, prompt: $1) })
}

@Observable
final class ReminderController {
    let browsers: BrowserAccess
    @ObservationIgnored var visit = TabVisit()
    var away = false
    private(set) var previewing = false
    private(set) var manual = false
    private(set) var stage = WritingReminder.Stage.quiet
    private(set) var message: String?
    private(set) var permissionNeeded = false
    var visible: Bool { stage != .quiet }
    var holdingWhip: Bool {
        switch stage {
        case .warning, .closing: true
        case .waving: message == nil
        case .quiet: false
        }
    }
    @ObservationIgnored private var reminder = WritingReminder()
    @ObservationIgnored private var pending: Task<Void, Never>?
    @ObservationIgnored private var targets: [VideoBrowser.Target] = []
    @ObservationIgnored private var armed = false

    init(browsers: BrowserAccess) { self.browsers = browsers }

    func reset() {
        guard armed || visible else { return }
        pending?.cancel()
        away = false
        previewing = false
        manual = false
        pending = nil
        targets = []
        reminder.reset()
        stage = .quiet
        message = nil
        permissionNeeded = false
        armed = false
    }

    /// Exercise the actual animation with a stand-in marker. There is no
    /// call to the browser client on this path.
    func preview() {
        reset()
        previewing = true
        stage = .closing
        pending = Task { [weak self, visit] in
            let demo = TabLocation(browser: .chrome, pid: 0, windowBounds: nil,
                                   index: 0, tabCount: 1, frontWindow: false)
            await visit.approach(demo)
            await visit.retreat()
            if !Task.isCancelled { self?.reset() }
        }
    }

    /// A deliberate Debug action uses the real browser client even when no
    /// project is open. It never changes the saved automatic reminder settings.
    func testYouTube(now: Date = .now, immediately: Bool) {
        reset()
        let settings = ReminderSettings()
        wrote(at: now - settings.delay)
        manual = true
        tick(at: now, settings: settings, eligible: true)
        if targets.isEmpty {
            message = "Chrome oder Safari starten"
        } else if immediately {
            reminder.closeNow()
            tick(at: now, settings: settings, eligible: true)
        }
    }

    func wrote(at date: Date) {
        if visible { reset() }
        armed = true
        reminder.wrote(at: date)
    }

    func tick(at time: Date, settings: ReminderSettings, eligible: @autoclosure () -> Bool) {
        guard armed else { return }
        let settings = manual ? ReminderSettings() : settings
        guard eligible(), settings.enabled else { reset(); return }
        reminder.update(at: time, settings: settings, eligible: true)
        guard stage != reminder.stage else { return }
        let previous = stage
        stage = reminder.stage
        switch stage {
        case .quiet:
            reset()
        case .warning where previous == .quiet:
            // Never include a browser launched after the warning.
            targets = browsers.running()
            if targets.isEmpty {
                var whipOnly = settings
                whipOnly.closeYouTube = false
                reminder.update(at: time, settings: whipOnly, eligible: true)
                stage = reminder.stage
            }
        case .closing:
            let current = browsers.running()
            let allowed = targets.filter(current.contains)
            pending = Task { [weak self, browsers, visit] in
                guard !Task.isCancelled else { return }
                let report = await browsers.close(allowed, visit)
                guard !Task.isCancelled, let self else { return }
                self.reminder.finished()
                self.stage = self.reminder.stage
                self.permissionNeeded = report.missingPermission
                if report.missingPermission {
                    self.message = "YouTube braucht Zugriff"
                } else if report.failed {
                    self.message = "Browser nicht erreichbar"
                } else if report.closed > 0 {
                    self.message = report.closed == 1 ? "1 YouTube-Tab geschlossen" : "\(report.closed) YouTube-Tabs geschlossen"
                }
                if self.manual && self.message == nil { self.message = "Kein YouTube-Tab gefunden" }
                self.pending = nil
            }
        default:
            break
        }
    }
}
