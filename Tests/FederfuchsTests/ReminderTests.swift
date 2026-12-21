import Foundation
import Testing
import FederfuchsKit
@testable import Federfuchs

private let start = Date(timeIntervalSinceReferenceDate: 700_000_000)
private let chrome = VideoBrowser.Target(browser: .chrome, pid: 101)
private let safari = VideoBrowser.Target(browser: .safari, pid: 202)

private var settings: ReminderSettings {
    var value = ReminderSettings()
    value.enabled = true
    value.closeYouTube = true
    value.minutes = 1
    return value
}

private func tempFile() -> URL {
    URL.temporaryDirectory.appending(path: "Federfuchs-reminder-\(UUID()).json")
}

private final class FakeBrowsers {
    var running = [chrome, safari]
    var lookups = 0
    var closed: [[VideoBrowser.Target]] = []
    var report = VideoBrowser.Result()
    var onClose: () -> Void = {}
    var cancelled = false
    var access: BrowserAccess {
        BrowserAccess(running: {
            self.lookups += 1
            return self.running
        }, close: { targets, _ in
            self.closed.append(targets)
            self.onClose()
            self.cancelled = Task.isCancelled
            return self.report
        }, authorize: { _, _ in
            Issue.record("A reminder must never request browser permission")
            return .unavailable
        })
    }
}

private func beginWarning(_ controller: ReminderController) {
    controller.wrote(at: start)
    controller.tick(at: start + 59, settings: settings, eligible: true)
    #expect(!controller.visible)
    controller.tick(at: start + 60, settings: settings, eligible: true)
    #expect(controller.stage == .warning(15))
}

private func advanceToLastSecond(_ controller: ReminderController) {
    for second in 61...74 {
        controller.tick(at: start + Double(second), settings: settings, eligible: true)
        #expect(controller.stage == .warning(75 - second))
    }
}

private func waitForClose(_ controller: ReminderController) async throws {
    let deadline = ContinuousClock.now + .seconds(2)
    while controller.stage == .closing && ContinuousClock.now < deadline {
        try await Task.sleep(for: .milliseconds(1))
    }
    try #require(controller.stage != .closing)
}

@Test func onlyWarnedBrowserProcessesAreEligibleOnce() async throws {
    let fake = FakeBrowsers()
    fake.report.closed = 2
    let controller = ReminderController(browsers: fake.access)
    beginWarning(controller)
    advanceToLastSecond(controller)
    #expect(fake.closed.isEmpty)
    // Chrome quit and was relaunched while the warning was visible.
    fake.running = [safari, .init(browser: .chrome, pid: chrome.pid + 1)]
    controller.tick(at: start + 75, settings: settings, eligible: true)
    #expect(controller.stage == .closing)
    try await waitForClose(controller)
    for second in 76...150 {
        controller.tick(at: start + Double(second), settings: settings, eligible: true)
    }
    #expect(fake.closed == [[safari]])
    #expect(controller.stage == .waving)
    #expect(controller.message == "2 YouTube-Tabs geschlossen")
    #expect(!controller.permissionNeeded)
    controller.reset()
    #expect(controller.message == nil)
    #expect(!controller.visible)
}

@Test(arguments: [false, true])
func browserFailuresDoNotAutomaticallyRequestAccess(missingPermission: Bool) async throws {
    let fake = FakeBrowsers()
    fake.report.missingPermission = missingPermission
    fake.report.failed = !missingPermission
    let controller = ReminderController(browsers: fake.access)
    beginWarning(controller)
    advanceToLastSecond(controller)
    controller.tick(at: start + 75, settings: settings, eligible: true)
    try await waitForClose(controller)
    #expect(controller.stage == .waving)
    #expect(controller.permissionNeeded == missingPermission)
    #expect(controller.message == (missingPermission ? "YouTube braucht Zugriff" : "Browser nicht erreichbar"))
    controller.wrote(at: start + 76)
    #expect(controller.message == nil)
    #expect(!controller.permissionNeeded)
    #expect(!controller.visible)
}

@Test func typingDuringCloseDiscardsLateResult() async throws {
    let fake = FakeBrowsers()
    let controller = ReminderController(browsers: fake.access)
    fake.report.missingPermission = true
    fake.onClose = { [weak controller] in
        controller?.away = true
        controller?.wrote(at: start + 76)
    }
    beginWarning(controller)
    advanceToLastSecond(controller)
    controller.tick(at: start + 75, settings: settings, eligible: true)
    try await waitForClose(controller)
    #expect(fake.cancelled)
    #expect(!controller.away)
    #expect(!controller.visible)
    #expect(controller.message == nil)
    #expect(!controller.permissionNeeded)
    controller.tick(at: start + 136, settings: settings, eligible: true)
    #expect(controller.stage == .warning(15))
}

@Test func emptyBrowserListShowsWhipOnly() {
    let fake = FakeBrowsers()
    fake.running = []
    let controller = ReminderController(browsers: fake.access)
    controller.wrote(at: start)
    controller.tick(at: start + 60, settings: settings, eligible: true)
    #expect(controller.stage == .waving)
    fake.running = [chrome]
    for second in 61...90 {
        controller.tick(at: start + Double(second), settings: settings, eligible: true)
    }
    #expect(controller.stage == .waving)
    #expect(fake.lookups == 1)
}

@Test func noBrowserLookupWithoutEligibleWriting() {
    let fake = FakeBrowsers()
    let controller = ReminderController(browsers: fake.access)
    controller.tick(at: start + 60, settings: settings, eligible: true)
    #expect(!controller.visible)
    var disabled = settings
    disabled.enabled = false
    controller.wrote(at: start)
    controller.tick(at: start + 60, settings: disabled, eligible: true)
    #expect(!controller.visible)
    controller.wrote(at: start)
    controller.tick(at: start + 60, settings: settings, eligible: false)
    #expect(!controller.visible)
    var wavingOnly = settings
    wavingOnly.closeYouTube = false
    controller.wrote(at: start)
    controller.tick(at: start + 60, settings: wavingOnly, eligible: true)
    #expect(controller.stage == .waving)
    #expect(fake.lookups == 0)
}

private enum Interruption: CaseIterable, Sendable {
    case cancel, disable, ineligible, typing, suspend
}

@Test(arguments: Interruption.allCases)
private func interruptedWarningDoesNotCloseOrRetry(_ reason: Interruption) {
    let fake = FakeBrowsers()
    let controller = ReminderController(browsers: fake.access)
    beginWarning(controller)
    advanceToLastSecond(controller)
    switch reason {
    case .cancel:
        controller.reset()
    case .disable:
        var disabled = settings
        disabled.enabled = false
        controller.tick(at: start + 75, settings: disabled, eligible: true)
    case .ineligible:
        controller.tick(at: start + 75, settings: settings, eligible: false)
    case .typing:
        controller.wrote(at: start + 74.5)
    case .suspend:
        controller.tick(at: start + 80, settings: settings, eligible: true)
    }
    #expect(!controller.visible)
    for second in 80...133 {
        controller.tick(at: start + Double(second), settings: settings, eligible: true)
        #expect(!controller.visible)
    }
    #expect(fake.lookups == 1)
    if reason == .typing {
        controller.tick(at: start + 134.5, settings: settings, eligible: true)
        #expect(controller.stage == .warning(15))
    }
}

@Test func preReminderSaveLoadsAndRetainsProgressAfterEditingSettings() throws {
    struct LegacySave: Encodable {
        var game = Game()
        var clock = FocusClock()
        var global = false
        var pinned = false
        var paused = true
    }
    let file = tempFile()
    defer { try? FileManager.default.removeItem(at: file) }
    var old = LegacySave()
    old.clock.work = 42
    old.clock.paused = 123
    for _ in 0..<9 { old.game.typeKey() }
    try JSONEncoder().encode(old).write(to: file)
    let desk = Desk(file: file, browsers: FakeBrowsers().access)
    #expect(desk.storageError == nil)
    #expect(desk.save.reminders == nil)
    #expect(desk.reminderSettings == ReminderSettings())
    desk.reminderSettings = settings
    desk.reminderSettings.closeYouTube = false
    desk.flush()
    let restored = Desk(file: file, browsers: FakeBrowsers().access)
    #expect(restored.storageError == nil)
    #expect(restored.game == old.game)
    #expect(restored.save.clock.work == 42)
    #expect(restored.save.clock.paused == 123)
    #expect(restored.save.paused && !restored.save.pinned && !restored.save.global)
    #expect(restored.reminderSettings.minutes == 1)
    #expect(!restored.reminderSettings.closeYouTube)
    #expect(!restored.reminder.visible)
}

private enum DeskChange: CaseIterable, Sendable {
    case settings, leaveAtelier, pause, onBreak, hide, abandon, reward, stop
}

@Test(arguments: DeskChange.allCases)
private func deskCancelsWarning(_ change: DeskChange) {
    let file = tempFile()
    defer { try? FileManager.default.removeItem(at: file) }
    let fake = FakeBrowsers()
    let desk = Desk(file: file, browsers: fake.access)
    desk.reminderSettings = settings
    let now = Date()
    desk.reminder.wrote(at: now - settings.delay)
    desk.reminder.tick(at: now, settings: settings, eligible: true)
    #expect(desk.reminder.stage == .warning(15))
    desk.panelVisible = {
        #expect(change == .hide)
        return false
    }
    switch change {
    case .settings: desk.reminderSettings.minutes = 2
    case .leaveAtelier: desk.navigate(.shop)
    case .pause:
        desk.save.paused = true
        desk.tick()
    case .onBreak:
        desk.save.clock.onBreak = true
        desk.tick()
    case .hide: desk.tick()
    case .abandon:
        desk.game.abandon()
        desk.tick()
    case .reward: desk.count(250)
    case .stop: desk.stop()
    }
    #expect(!desk.reminder.visible)
    desk.reminder.tick(at: now + 1, settings: settings, eligible: true)
    #expect(!desk.reminder.visible)
    #expect(fake.lookups == 1)
}
