import Foundation
import Testing
import FederfuchsKit

private let start = Date(timeIntervalSince1970: 1_750_000_000)

@Test func requiresActualWritingAndFullWarning() {
    var reminder = WritingReminder()
    let settings = ReminderSettings()
    reminder.update(at: start, settings: settings, eligible: true)
    #expect(reminder.stage == .quiet)
    reminder.wrote(at: start)
    for second in 1...299 {
        reminder.update(at: start + Double(second), settings: settings, eligible: true)
    }
    #expect(reminder.stage == .quiet)
    for second in 300...314 {
        reminder.update(at: start + Double(second), settings: settings, eligible: true)
        #expect(reminder.stage == .warning(315 - second))
    }
    reminder.update(at: start + 315, settings: settings, eligible: true)
    #expect(reminder.stage == .closing)
    reminder.finished()
    for second in 316...670 {
        reminder.update(at: start + Double(second), settings: settings, eligible: true)
    }
    #expect(reminder.stage == .waving)
    reminder.wrote(at: start + 671)
    #expect(reminder.stage == .quiet)
}

@Test func cancelsBeforeDeadlineAndDoesNotRetryAfterBreak() {
    let settings = ReminderSettings()
    var active = WritingReminder()
    active.wrote(at: start)
    active.update(at: start + 300, settings: settings, eligible: true)
    #expect(active.stage == .warning(15))
    for second in 301...314 {
        active.update(at: start + Double(second), settings: settings, eligible: true)
    }
    #expect(active.stage == .warning(1))
    var typing = active
    typing.wrote(at: start + 314.5)
    typing.update(at: start + 315, settings: settings, eligible: true)
    #expect(typing.stage == .quiet)
    var cancelled = active
    cancelled.reset()
    cancelled.update(at: start + 315, settings: settings, eligible: true)
    #expect(cancelled.stage == .quiet)
    var suspended = active
    suspended.update(at: start + 500, settings: settings, eligible: true)
    #expect(suspended.stage == .quiet)
    active.update(at: start + 315, settings: settings, eligible: false)
    active.update(at: start + 316, settings: settings, eligible: true)
    #expect(active.stage == .quiet)
}

@Test func whipCanRunAloneOrBeDisabled() {
    var reminder = WritingReminder()
    var settings = ReminderSettings()
    settings.closeYouTube = false
    settings.minutes = 1
    reminder.wrote(at: start)
    for second in 0...100 {
        reminder.update(at: start + Double(second), settings: settings, eligible: true)
    }
    #expect(reminder.stage == .waving)
    settings.enabled = false
    reminder.update(at: start + 101, settings: settings, eligible: true)
    #expect(reminder.stage == .quiet)
    settings.minutes = Int.max
    #expect(settings.delay == 3600)
    settings.minutes = Int.min
    #expect(settings.delay == 60)
}

@Test(arguments: [
    "https://youtube.com", "https://www.youtube.com/watch?v=example", "https://m.youtube.com/shorts/123",
    "http://youtu.be/video", "https://WWW.YOUTUBE.COM:443/", "https://www.youtu.be/"
])
func recognizesVideoTabs(_ address: String) {
    #expect(YouTubePage.matches(address))
}

@Test(arguments: [
    "https://studio.youtube.com/", "https://music.youtube.com/", "https://mail.example.com/?url=www.youtube.com",
    "https://www.youtube.com.example.com/", "https://notyoutube.com/", "https://youtube.com@example.org/",
    "https://example.org/youtube.com", "about:blank", "file://youtube.com/index.html", "chrome://youtube.com",
    "youtube.com", "invalid", ""
])
func leavesUnrelatedTabsAlone(_ address: String) {
    #expect(!YouTubePage.matches(address))
}
