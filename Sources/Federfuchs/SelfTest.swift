import AppKit
import FederfuchsKit

enum SelfTest {
    static func run(_ desk: Desk, window: NSWindow, file: URL) async {
        func check(_ condition: Bool, _ name: String) {
            if !condition { print("FAIL \(name)"); exit(1) }
            print("PASS \(name)")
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
            try? await Task.sleep(for: .milliseconds(200))
        }
        do {
            await click(220, 500)
            check(desk.page == .skills, "click skills")
            await click(414, 20)
            check(desk.page == .settings, "click settings")
            await click(48, 500)
            check(desk.page == .home, "click home")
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
        NSApp.terminate(nil)
    }
}
