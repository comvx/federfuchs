import Foundation
import Testing
import FederfuchsKit
@testable import Federfuchs

@Test(arguments: TestScenario.allCases)
func scenariosNeverOverwriteThePlayersSave(_ scenario: TestScenario) throws {
    let file = URL.temporaryDirectory.appending(path: "Federfuchs-scenario-\(UUID()).json")
    defer { try? FileManager.default.removeItem(at: file) }
    let desk = Desk(file: file)
    desk.count(45)
    desk.save.paused = true
    desk.save.pinned = false
    desk.save.clock.work = 40
    desk.reminderSettings.minutes = 13
    let originalGame = desk.game
    desk.startTestGame(scenario)
    #expect(desk.testingGame)
    #expect(!desk.save.global && !desk.save.paused && !desk.reminderSettings.closeYouTube)
    #expect(desk.game != originalGame)
    switch scenario {
    case .shop:
        #expect(desk.game.coins == 5000)
        #expect(desk.secondShelf && desk.page == .shop && desk.category == .places)
        for item in [Game.outfits[4], Game.places[7], Game.machines[3], Game.furs[5]] {
            #expect(desk.game.select(item) == true)
            #expect(desk.game.equipped(item))
        }
    case .timer:
        #expect(desk.page == .timer && desk.save.clock.running)
        #expect(desk.save.clock.remaining(at: desk.now) == 5)
    case .mission:
        #expect(desk.game.reward == nil)
        desk.count(1)
        #expect(desk.game.reward != nil)
    case .mail:
        let letter = try #require(desk.game.reward?.letter)
        #expect(desk.game.claim() == true)
        #expect(desk.game.read(letter) == true)
        #expect(desk.game.select(Game.places[3]) == true)
    case .goal:
        #expect(desk.game.minimalist)
        desk.count(1)
        #expect(desk.game.journal.count == 1)
    case .reward:
        #expect(desk.game.claim() == true)
        #expect(desk.game.coins == 36)
    }
    let before = try Data(contentsOf: file)
    desk.flush()
    let original = Desk(file: file)
    #expect(original.game == originalGame)
    #expect(!original.testingGame)
    desk.startTestGame(.shop)
    #expect(desk.game.select(Game.places[5]) == true)
    desk.stop()
    #expect(try Data(contentsOf: file) == before)
    desk.endTestGame()
    desk.flush()
    #expect(try Data(contentsOf: file) == before)
    #expect(desk.page == .home && !desk.testingGame)
    #expect(desk.game == originalGame && desk.save.paused && !desk.save.pinned)
    #expect(desk.save.clock.work == 40 && desk.reminderSettings.minutes == 13)
}

@Test func realDebugActionIsDeliberateAndWorksWithNoProject() async throws {
    let file = URL.temporaryDirectory.appending(path: "Federfuchs-countdown-\(UUID()).json")
    defer { try? FileManager.default.removeItem(at: file) }
    let chrome = VideoBrowser.Target(browser: .chrome, pid: 808)
    var calls = 0
    let browser = BrowserAccess(running: { [chrome] }, close: { targets, _ in
        #expect(targets == [chrome])
        calls += 1
        return .init(closed: 1)
    })
    let desk = Desk(file: file, browsers: browser)
    desk.game.abandon()
    desk.reminderSettings.enabled = false
    desk.reminderSettings.closeYouTube = false
    let inactive = desk.reminderSettings
    let now = Date()
    desk.reminder.testYouTube(now: now, immediately: false)
    #expect(desk.reminder.stage == .warning(15))
    desk.count(1)
    #expect(!desk.reminder.visible && !desk.reminder.manual)
    #expect(desk.game.words == 0 && calls == 0)
    desk.reminder.testYouTube(now: now, immediately: false)
    for second in 1...14 {
        desk.reminder.tick(at: now + Double(second), settings: inactive, eligible: true)
        #expect(desk.reminder.stage == .warning(15 - second))
        #expect(calls == 0)
    }
    desk.reminder.tick(at: now + 15, settings: inactive, eligible: true)
    for _ in 0..<100 where desk.reminder.stage == .closing { try await Task.sleep(for: .milliseconds(2)) }
    #expect(calls == 1 && desk.reminder.message == "1 YouTube-Tab geschlossen")
    desk.reminder.testYouTube(now: now, immediately: true)
    #expect(desk.reminder.stage == .closing)
    for _ in 0..<100 where desk.reminder.stage == .closing { try await Task.sleep(for: .milliseconds(2)) }
    #expect(calls == 2)
    #expect(desk.reminderSettings == inactive && desk.game.active == nil)
    desk.reminder.testYouTube(now: now, immediately: true)
    desk.navigate(.shop)
    await Task.yield()
    #expect(calls == 2 && !desk.reminder.visible)
}

@Test func demoAndMissingBrowserDoNotSendClose() async {
    let controller = ReminderController(browsers: BrowserAccess(close: { _, _ in
        Issue.record("No real tab should be addressed")
        return .init()
    }))
    controller.testYouTube(immediately: true)
    #expect(controller.message == "Chrome oder Safari starten")
    controller.preview()
    #expect(controller.previewing && !controller.manual)
    for _ in 0..<100 where controller.previewing { await Task.yield() }
    #expect(!controller.visible)
}
