import AppKit
import FederfuchsKit

enum SelfTest {
    static func run(_ desk: Desk, window: NSWindow, file: URL) async {
        func check(_ condition: Bool, _ name: String) {
            if !condition { print("FAIL \(name)"); exit(1) }
            print("PASS \(name)")
        }
        if CommandLine.arguments.contains("--verify-relaunch") {
            check(desk.storageError == nil && desk.game.outfit == 1 && desk.game.place == 3,
                  "restart retains purchases and gifts")
            check(desk.game.active == Game.projects[1] && desk.game.words == 2, "restart retains mission progress")
            print("SELFTEST complete")
            NSApp.terminate(nil)
            return
        }
        desk.start()
        try? await Task.sleep(for: .milliseconds(350))
        check(window.isVisible && window.canBecomeKey, "window accepts input")
        func click(_ x: CGFloat, _ y: CGFloat) async {
            for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
                if let event = NSEvent.mouseEvent(with: type, location: NSPoint(x: x, y: window.frame.height - y),
                    modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                    windowNumber: window.windowNumber, context: nil, eventNumber: 1, clickCount: 1, pressure: 1) {
                    NSApp.postEvent(event, atStart: false)
                }
            }
            try? await Task.sleep(for: .milliseconds(120))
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
            await click(294, 20)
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
            await click(110, 108)
            check(desk.outfits, "click outfits")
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
        desk.outfits = false
        desk.navigate(.home)
        desk.count(250)
        try? await Task.sleep(for: .milliseconds(200))
        check(desk.game.reward?.pay == 36, "first reward")
        await click(220, 420)
        check(desk.game.coins == 36 && desk.page == .projects && desk.game.active == nil, "claim and choose mission")
        await click(300, 500)
        await click(312, 276)
        check(desk.game.coins == 36 && desk.game.place == 0, "unaffordable purchase blocked")
        await closeAboutWindow()
        await click(110, 108)
        await click(312, 276)
        check(desk.game.coins == 1 && desk.game.outfit == 1, "buy scarf")
        await click(110, 276)
        check(desk.game.outfit == 0, "remove scarf")
        await click(312, 276)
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
        check(desk.page == .shop && !desk.outfits, "show gift in shop")
        await click(312, 436)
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
