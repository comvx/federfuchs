import AppKit
import FederfuchsKit

enum SelfTest {
    static let browsers = BrowserAccess(
        running: { [.init(browser: .chrome, pid: 0)] },
        close: { targets, visit in
            guard targets == [.init(browser: .chrome, pid: 0)] else { return .init(failed: true) }
            let tab = TabLocation(browser: .chrome, pid: 0, windowBounds: nil, index: 0, tabCount: 1, frontWindow: false)
            await visit.approach(tab)
            await visit.retreat()
            return .init(closed: 1)
        },
        authorize: { _, prompt in prompt ? .granted : .needsConsent }
    )
    static func run(_ desk: Desk, window: NSWindow, file: URL) async {
        func check(_ condition: Bool, _ name: String) {
            if !condition { print("FAIL \(name)"); exit(1) }
            print("PASS \(name)")
            fflush(nil)
        }
        if CommandLine.arguments.contains("--verify-relaunch") {
            check(desk.storageError == nil && desk.game.outfit == 1 && desk.game.place == 3,
                  "restart retains purchases and gifts")
            check(desk.game.active == Game.projects[1] && desk.game.words == 2, "restart retains mission progress")
            print("SELFTEST complete")
            NSApp.terminate(nil)
            return
        }
        // Keep scrolling in the user's foreground application from changing
        // the scripted targets. The wheel test dispatches to this panel only.
        let blocker = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { _ in nil }
        defer { if let blocker { NSEvent.removeMonitor(blocker) } }
        if let screen = window.screen { window.setFrameOrigin(NSPoint(x: screen.visibleFrame.minX + 12, y: screen.visibleFrame.minY + 12)) }
        // The self-test has a simulated browser and sends events directly to
        // its own window. It can run on a CI desktop without a visible Space.
        desk.panelVisible = { [weak window] in
            guard let window else { return false }
            return window.isVisible && !window.isMiniaturized
        }
        desk.reminderSessionActive = { true }
        desk.start()
        try? await Task.sleep(for: .milliseconds(350))
        check(window.isVisible && window.canBecomeKey, "window accepts input")
        func click(_ x: CGFloat, _ y: CGFloat, clickCount: Int = 1) async {
            for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
                if let event = NSEvent.mouseEvent(with: type, location: NSPoint(x: x, y: window.frame.height - y),
                    modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                    windowNumber: window.windowNumber, context: nil, eventNumber: 1, clickCount: clickCount, pressure: 1) {
                    NSApp.postEvent(event, atStart: false)
                }
            }
            try? await Task.sleep(for: .milliseconds(190))
        }
        func wheel(_ pixels: Int32) async {
            window.displayIfNeeded()
            guard let event = CGEvent(scrollWheelEvent2Source: nil, units: .pixel, wheelCount: 1,
                                      wheel1: pixels, wheel2: 0, wheel3: 0) else { return }
            let point = NSPoint(x: 110, y: window.frame.height - 210)
            let screenPoint = window.convertPoint(toScreen: point)
            event.location = CGPoint(x: screenPoint.x, y: (NSScreen.screens.first?.frame.maxY ?? 0) - screenPoint.y)
            if let wheel = NSEvent(cgEvent: event), let target = window.contentView?.hitTest(point) {
                if window.occlusionState.contains(.visible) {
                    target.scrollWheel(with: wheel)
                } else if let scroll = target.enclosingScrollView {
                    // AppKit ignores wheel events on an occluded desktop. Apply
                    // the same pixel delta to the native clip view in that case.
                    let clip = scroll.contentView
                    var bounds = clip.bounds
                    bounds.origin.y -= wheel.scrollingDeltaY
                    clip.scroll(to: clip.constrainBoundsRect(bounds).origin)
                    scroll.reflectScrolledClipView(clip)
                    print("INFO occluded panel, using native clip view")
                }
            }
            try? await Task.sleep(for: .milliseconds(450))
            window.displayIfNeeded()
        }
        func waitUntil(_ label: String, _ ready: () -> Bool) async {
            let end = ContinuousClock.now + .seconds(5)
            while ContinuousClock.now < end && !ready() { try? await Task.sleep(for: .milliseconds(16)) }
            check(ready(), label)
        }
        func debugShortcut() async {
            let event = NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [.command, .shift],
                                         timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                                         context: nil, characters: "D", charactersIgnoringModifiers: "D",
                                         isARepeat: false, keyCode: 2)!
            let handled = NSApp.mainMenu?.performKeyEquivalent(with: event) == true
            try? await Task.sleep(for: .milliseconds(150))
            check(handled && desk.page == .debug, "Shift-Command-D menu shortcut opens Debug")
        }
        func debugChecks() async {
            let original = desk.game
            await debugShortcut()
            await click(128, 146)
            check(desk.page == .home && desk.sleeping, "Debug forces sleep")
            await debugShortcut()
            await click(48, 146)
            check(desk.page == .home && desk.typing && !desk.sleeping && desk.game == original,
                  "Debug typing animation preserves the word count")
            await debugShortcut()
            await click(264, 193)
            check(desk.page == .home && desk.reminder.manual && desk.reminder.stage == .warning(15),
                  "Debug starts the 15-second warning with simulated Chrome")
            desk.fox.synchronize()
            check(!desk.fox.outside && desk.fox.spritePanel?.isVisible != true && desk.reminder.holdingWhip,
                  "countdown and whip stay inside the studio")
            await click(371, 239)
            await waitUntil("cancel returns the fox") { !desk.reminder.visible && !desk.fox.outside }
            await click(414, 20)
            await click(161, 407)
            check(desk.page == .debug, "settings opens Debug")
            await click(76, 388)
            check(desk.testingGame && desk.page == .shop && desk.game.coins == 5_000, "start test shop")
            await wheel(-307)
            check(desk.shelf == 2, "scroll down to Natur")
            await wheel(307)
            check(desk.shelf == 1, "scroll up to Draußen")
            await click(110, 206)
            check(desk.previewItem == Game.places[4], "open full-size Palmenstrand preview")
            await click(40, 353)
            check(desk.previewItem == Game.places[3] && !desk.game.owns(Game.places[3]), "view letter-only prize")
            await click(400, 353)
            check(desk.previewItem == Game.places[4] && desk.game.coins == 5_000, "preview never spends coins")
            await click(58, 66)
            check(desk.previewItem == nil && desk.shelf == 1, "preview returns to the right theme")
            for (x, y, place) in [(110, 293, 4), (312, 293, 5), (110, 441, 6), (312, 441, 7)] {
                await click(CGFloat(x), CGFloat(y))
                check(desk.game.place == place, "buy " + Game.places[place].title)
            }
            for shelf in 2...4 {
                await click(CGFloat(60 + 80 * shelf), 148)
                check(desk.shelf == shelf, "select " + ShopCategory.places.sections[shelf])
                for card in 0..<4 {
                    let item = Game.places[shelf * 4 + card]
                    let before = desk.game.coins
                    await click(card % 2 == 0 ? 110 : 312, card < 2 ? 296 : 445)
                    check(desk.game.equipped(item) && desk.game.coins == before - (item.price ?? 0), "buy " + item.title)
                }
            }
            // Exercise every old/new section pair, including leaving the
            // five-location picker for a one-section shop on the next frame.
            let stores = ShopCategory.allCases.flatMap { store in
                store.sections.indices.map { (store, $0) }
            }
            let budget = desk.game.coins
            await click(312, 354)
            check(desk.previewItem == Game.places.last, "view Pilzdorf in the large preview")
            await click(400, 353)
            check(desk.previewItem == Game.places.first, "wrap from final place to first")
            await click(40, 353)
            check(desk.previewItem == Game.places.last, "wrap from first place to final")
            await click(58, 66)
            for from in stores {
                for to in stores {
                    for (category, shelf) in [from, to] {
                        desk.openStore(category, shelf: shelf)
                        try? await Task.sleep(for: .milliseconds(22))
                        window.displayIfNeeded()
                        if desk.category != category || desk.shelf != shelf {
                            check(false, "expected \(category) section \(shelf), got \(desk.category) section \(desk.shelf)")
                        }
                    }
                }
            }
            check(desk.game.coins == budget && desk.page == .shop, "all \(stores.count * stores.count) shop transitions")
            await click(70, 108)
            check(desk.category == .places && desk.shelf == 0, "reopen location grid at the first theme")
            await click(140, 148)
            check(desk.shelf == 1, "jump to owned outdoor locations")
            await click(312, 445)
            check(desk.game.place == 7 && desk.game.coins == budget, "return to an owned location at no cost")
            await click(165, 108)
            check(desk.category == .outfits && desk.shelf == 0, "open accessories")
            await wheel(-339)
            check(desk.shelf == 1, "scroll down to new hats")
            await wheel(339)
            check(desk.shelf == 0, "scroll up to accessories")
            await click(300, 65)
            check(desk.category == .outfits && desk.shelf == 1, "open new hat shelf")
            await click(110, 269)
            check(desk.game.outfit == 4, "equip crown")
            await click(265, 108)
            let balance = desk.game.coins
            for index in 0...5 {
                await click(CGFloat(80 + 56 * index), 346)
                check(desk.category == .furs && desk.furSelection == index && desk.game.fur == 0 &&
                      desk.game.coins == balance, "preview " + Game.furs[index].title + " without a purchase")
            }
            await click(353, 398)
            check(desk.game.fur == 5, "equip ice blue")
            await click(370, 108)
            await click(312, 421)
            check(desk.game.machine == 3 && desk.game.payout(Game.projects[0]) == 46, "Goldfeder improves payout")
            await click(48, 500)
            await click(318, 20)
            await waitUntil("desktop actor wears the selected fur and crown") {
                guard let pose = (desk.fox.spritePanel?.contentView as? ActorView)?.sprite else { return false }
                return pose.outfit == 4 && pose.fur == 5 && desk.fox.outside
            }
            await click(318, 20)
            await waitUntil("fox returns to volcano beach") { !desk.fox.outside }
            await click(233, 20)
            check(!desk.testingGame && desk.game == original, "exit test shop without real purchases")
            await debugShortcut()
            await click(222, 388)
            check(desk.testingGame && desk.game.words == 49 && desk.game.reward == nil, "test mission almost complete")
            desk.count(1)
            check(desk.game.reward?.pay == 36, "test mission completes with one key")
            await click(233, 20)
            check(desk.game == original && !desk.testingGame, "real mission returns intact")
            await debugShortcut()
            await click(80, 426)
            check(desk.testingGame && desk.game.reward?.letter != nil, "reward with a letter in test game")
            await click(233, 20)
            desk.sleeping = false
            desk.typing = false
        }
        if !CommandLine.arguments.contains("--desktop-only") {
            await debugChecks()
            if CommandLine.arguments.contains("--debug-only") {
                print("SELFTEST complete")
                NSApp.terminate(nil)
                return
            }
        }
        func desktopChecks() async {
            await click(318, 20)
            await waitUntil("paw button opens desktop actor") { desk.fox.spritePanel?.isVisible == true }
            guard let sprite = desk.fox.spritePanel, let actor = sprite.contentView as? ActorView else { exit(1) }
            check(desk.fox.outside && sprite.ignoresMouseEvents && !sprite.canBecomeKey && !sprite.canBecomeMain,
                  "desktop actor cannot consume mouse or keyboard input")
            await waitUntil("fox travels outside the room") { !window.frame.contains(sprite.frame.origin) }
            await click(318, 20)
            await waitUntil("paw button recalls fox") { !desk.fox.outside && !sprite.isVisible }
            await click(318, 20)
            await waitUntil("paw visit settles next to panel") { actor.sprite?.pose == .idle && sprite.isVisible }
            let standing = sprite.frame
            try? await Task.sleep(for: .milliseconds(640))
            check(sprite.frame == standing && actor.sprite?.pose == .idle, "fox stays put beside window")
            await waitUntil("paw visit ends automatically") { !desk.fox.outside && !sprite.isVisible }
            await click(318, 20)
            await waitUntil("second visit starts") { sprite.isVisible }
            let original = desk.game
            desk.count(1)
            await waitUntil("typing recalls fox to studio") { !desk.fox.outside && !sprite.isVisible }
            desk.game = original
            desk.reminder.reset()
            await click(414, 20)
            await click(188, 364)
            check(desk.page == .reminders, "open reminder settings")
            await click(200, 143)
            check(desk.reminderSettings.minutes == 6, "change idle duration")
            await click(369, 109)
            await waitUntil("preview uses a stand-in tab") { desk.fox.markerPanel?.isVisible == true }
            await waitUntil("whip reaches contact frame") { actor.sprite?.pose == .strike(DesktopFox.contact) }
            guard let badge = desk.fox.markerPanel, let tag = badge.contentView as? TabMarker else { exit(1) }
            let contact = badge.convertPoint(toScreen: tag.closePoint)
            let feet = sprite.convertPoint(toScreen: ActorView.pivot(right: actor.right))
            let expected = ActorView.feet(atImpact: contact, right: actor.right)
            check(abs(expected.x - feet.x) <= 1 && abs(expected.y - feet.y) <= 1, "whip strikes tab close icon")
            check(badge.ignoresMouseEvents && !badge.canBecomeKey, "target accepts no input")
            await waitUntil("preview finishes and returns fox") {
                !desk.reminder.visible && !desk.fox.outside && !badge.isVisible && !sprite.isVisible
            }
            check(desk.page == .home && desk.game.words == 0, "preview leaves game unchanged")
            desk.reminder.preview()
            await waitUntil("second preview starts") { desk.reminder.away }
            desk.reminder.reset()
            await waitUntil("cancel hides both overlays") { !badge.isVisible && !sprite.isVisible }
            desk.reminder.testYouTube(immediately: true)
            await waitUntil("simulated live target is visible") { badge.isVisible && desk.fox.outside }
            await waitUntil("fox returns even while the close result is displayed") {
                desk.reminder.message == "1 YouTube-Tab geschlossen" && !desk.fox.outside && !sprite.isVisible
            }
            desk.fox.synchronize()
            check(!desk.fox.outside && !desk.reminder.holdingWhip && !badge.isVisible,
                  "close result does not send fox out again")
            desk.reminder.reset()
            let now = Date()
            var whip = ReminderSettings()
            whip.closeYouTube = false
            desk.reminder.wrote(at: now - whip.delay)
            desk.reminder.tick(at: now, settings: whip, eligible: true)
            desk.fox.synchronize()
            check(!desk.fox.outside && desk.reminder.holdingWhip && !sprite.isVisible,
                  "whip-only reminder stays in the window")
            desk.reminder.reset()
        }
        await desktopChecks()
        if CommandLine.arguments.contains("--desktop-only") {
            print("SELFTEST complete")
            NSApp.terminate(nil)
            return
        }
        func closeAboutWindow() async {
            NSApp.orderFrontStandardAboutPanel(nil)
            try? await Task.sleep(for: .milliseconds(200))
            let about = NSApp.windows.first { $0 !== window && $0.isVisible && $0.styleMask.contains(.titled) }
            check(about != nil, "about panel opened from " + desk.page.title)
            about?.performClose(nil)
            // AppKit defers its last-window check to the following run loop.
            try? await Task.sleep(for: .milliseconds(300))
            check(window.isVisible && about?.isVisible != true, "auxiliary close keeps game alive")
        }
        do {
            await click(220, 500)
            check(desk.page == .skills, "click skills")
            await click(414, 20)
            check(desk.page == .settings, "click settings")
            await click(48, 500)
            check(desk.page == .home, "click home")
            await click(384, 20)
            check(!desk.save.pinned && window.level == .normal, "unpin")
            await click(384, 20)
            check(desk.save.pinned && window.level == .floating, "pin")
            await click(350, 20)
            check(desk.compact && window.frame.size == Ink.miniSize, "compact layout")
            let buttons: [NSWindow.ButtonType] = [.closeButton, .miniaturizeButton, .zoomButton]
            check(buttons.allSatisfy { window.standardWindowButton($0)?.isHidden == true },
                  "mini view hides all titlebar controls")
            await click(158, 107, clickCount: 2)
            check(buttons.allSatisfy { window.standardWindowButton($0)?.isHidden == false },
                  "restore titlebar controls")
            check(!desk.compact && window.frame.size == Ink.panelSize, "restore layout")
            await click(220, 284)
            check(desk.game.mood == 100, "click care")
            await click(345, 443)
            check(desk.page == .settings, "click permission explainer")
            await click(160, 108)
            check(desk.game.minimalist && desk.page == .goals, "click free writing")
            await click(75, 194)
            check(desk.game.active?.words == 500 && desk.page == .home, "start goal from form")
            desk.game.abandon()
            desk.changeMode(false)
            try? await Task.sleep(for: .milliseconds(200))
            await click(300, 500)
            check(desk.page == .shop, "click shop")
            await click(165, 108)
            check(desk.category == .outfits, "click outfits")
            await click(48, 500)
            await click(364, 284)
            check(desk.page == .timer, "click timer")
            await click(250, 108)
            check(desk.save.clock.onBreak, "select break")
            await click(159, 237)
            check(desk.save.clock.running, "click start")
            await click(159, 237)
            check(!desk.save.clock.running && desk.save.clock.paused != nil, "click pause")
            await click(260, 237)
            await click(187, 108)
            check(!desk.save.clock.onBreak && desk.save.clock.paused == nil, "click reset and focus")
            await click(48, 500)
        }
        func key() {
            if let event = NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [],
                                           timestamp: 0, windowNumber: window.windowNumber, context: nil,
                                           characters: "a", charactersIgnoringModifiers: "a", isARepeat: false, keyCode: 0) {
                NSApp.sendEvent(event)
            }
        }
        for _ in 0..<5 { key() }
        check(desk.game.words == 1 && desk.typing, "local typing")
        desk.save.paused = true
        for _ in 0..<5 { key() }
        check(desk.game.words == 1, "pause")
        desk.save.paused = false
        desk.sample(150)
        desk.sample(155)
        desk.sample(0)
        check(desk.game.words == 2, "aggregate delta and reset")
        desk.changeMode(true)
        key()
        check(desk.page == .goals && desk.game.words == 0, "mode switch")
        desk.game.startGoal(title: "Anfang", words: 1)
        desk.navigate(.home)
        desk.count(8)
        check(desk.game.journal.count == 1, "goal complete")
        desk.flush()
        let second = Desk(file: file)
        check(second.game == desk.game, "disk round trip")
        second.changeMode(false)
        check(second.game.words == 2, "preserved campaign")
        var timer = FocusClock()
        let date = Date()
        timer.toggle(at: date)
        timer.toggle(at: date + 60)
        check(timer.paused == 1440, "pause timer")
        timer.toggle(at: date + 120)
        check(timer.advance(at: date + 1560) && timer.onBreak && timer.running, "start break")
        check(timer.advance(at: date + 1860) && !timer.onBreak && !timer.running, "end break")
        desk.toggleTimer()
        try? await Task.sleep(for: .seconds(1))
        check(desk.save.clock.running && !desk.typing, "timer and idle callbacks")
        desk.save = Save()
        desk.openStore(.places)
        desk.navigate(.home)
        desk.count(250)
        try? await Task.sleep(for: .milliseconds(200))
        check(desk.game.reward?.pay == 36, "first reward")
        await click(220, 420)
        check(desk.game.coins == 36 && desk.page == .projects && desk.game.active == nil, "claim and choose mission")
        await click(300, 500)
        await click(312, 293)
        check(desk.game.coins == 36 && desk.game.place == 0, "unaffordable purchase blocked")
        await closeAboutWindow()
        await click(165, 108)
        await click(312, 269)
        check(desk.game.coins == 1 && desk.game.outfit == 1, "buy scarf")
        await click(110, 269)
        check(desk.game.outfit == 0, "remove scarf")
        await click(312, 269)
        check(desk.game.coins == 1 && desk.game.outfit == 1, "equip owned item without charging")
        await click(135, 500)
        await closeAboutWindow()
        await click(380, 144)
        check(desk.page == .home && desk.game.active == Game.projects[0], "start mission after shop")
        await click(135, 500)
        await click(277, 130)
        check(desk.game.active == nil, "discard empty mission")
        await click(380, 210)
        check(desk.game.active == Game.projects[1] && desk.page == .home, "start different mission")
        desk.count(599)
        check(desk.game.letters.isEmpty, "no mail while typing")
        key()
        try? await Task.sleep(for: .milliseconds(150))
        check(desk.game.reward?.letter != nil, "reward includes new mail")
        await click(220, 420)
        check(desk.page == .mail && desk.unread == 1, "navigate to inbox")
        await click(110, 128)
        check(desk.unread == 0 && desk.game.owns(Game.places[3]), "read letter and unlock gift")
        await click(100, 284)
        check(desk.page == .shop && desk.category == .places, "show gift in shop")
        await click(312, 441)
        check(desk.game.place == 3, "equip gift")
        await click(220, 500)
        await click(370, 380)
        check(desk.game.level(.scope) == 2, "buy scope upgrade")
        await click(135, 500)
        await click(380, 210)
        check(desk.game.active == Game.projects[1], "return to mission after upgrade")
        desk.count(10)
        print("SELFTEST complete")
        window.performClose(nil)
        try? await Task.sleep(for: .seconds(2))
        check(false, "closing the game panel should quit")
    }
}
