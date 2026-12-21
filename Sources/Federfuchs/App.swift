import SwiftUI
import FederfuchsKit

@main
struct FederfuchsApp {
    static func main() {
        let app = NSApplication.shared
        let delegate = Companion()
        app.setActivationPolicy(.regular)
        app.delegate = delegate
        withExtendedLifetime(delegate) { app.run() }
    }
}

final class Companion: NSObject, NSApplicationDelegate, NSWindowDelegate, NSMenuItemValidation {
    private var panel: NSPanel!
    private var desk: Desk!
    private let env = ProcessInfo.processInfo.environment

    func applicationDidFinishLaunching(_ notification: Notification) {
        let testing = CommandLine.arguments.contains("--selftest") || env["APP_SNAPSHOT"] != nil
        let override = env["APP_STORE"].map { URL(fileURLWithPath: $0) }
        if testing && override?.deletingLastPathComponent().resolvingSymlinksInPath().path.hasPrefix(URL(fileURLWithPath: "/tmp").resolvingSymlinksInPath().path + "/") != true {
            print("Set APP_STORE to a temporary file in /tmp.")
            exit(1)
        }
        let file = override ?? URL.applicationSupportDirectory.appending(path: "Federfuchs/Spielstand.json")
        desk = Desk(file: file, browsers: testing ? SelfTest.browsers : .live)
        let frame = NSRect(origin: .zero, size: Ink.panelSize)
        panel = DeskPanel(contentRect: frame, styleMask: [.titled, .closable, .miniaturizable, .fullSizeContentView],
                        backing: .buffered, defer: false)
        panel.delegate = self
        (panel as? DeskPanel)?.restoreAtelier = { [weak self] in
            guard let desk = self?.desk, desk.compact else { return false }
            desk.toggleSize()
            return true
        }
        panel.title = "Federfuchs"
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.isMovableByWindowBackground = true
        panel.isRestorable = false
        panel.isFloatingPanel = true
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.level = desk.save.pinned ? .floating : .normal
        desk.panelVisible = { [weak panel] in
            guard let panel else { return false }
            return panel.isVisible && !panel.isMiniaturized && panel.occlusionState.contains(.visible)
        }
        desk.pinWindow = { [weak self] pin in self?.panel.level = pin ? .floating : .normal }
        desk.resize = { [weak self] compact in
            guard let panel = self?.panel else { return }
            for button in [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton] {
                panel.standardWindowButton(button)?.isHidden = compact
            }
            let old = panel.frame
            let size = compact ? Ink.miniSize : Ink.panelSize
            let rect = NSRect(x: old.maxX - size.width, y: old.maxY - size.height,
                              width: size.width, height: size.height)
            var origin = rect.origin
            if let visible = panel.screen?.visibleFrame {
                origin.x = min(max(origin.x, visible.minX), visible.maxX - size.width)
                origin.y = min(max(origin.y, visible.minY), visible.maxY - size.height)
            }
            panel.setFrame(NSRect(origin: origin, size: size), display: true)
        }
        let view = NSHostingView(rootView: ContentView(desk: desk))
        view.sizingOptions = []
        view.frame = frame
        panel.contentView = view
        panel.setContentSize(Ink.panelSize)
        panel.center()
        if !testing {
            panel.setFrameAutosaveName("Federfuchs")
            panel.setContentSize(Ink.panelSize)
        }
        if env["APP_SNAPSHOT"] == nil { desk.fox.install(desk: desk, panel: panel) }
        buildMenus()
        NSApp.activate()
        panel.makeKeyAndOrderFront(nil)
        if let directory = env["APP_SNAPSHOT"] {
            Task { await Snapshot.run(desk, panel: panel, directory: directory) }
        } else if testing {
            Task { await SelfTest.run(desk, window: panel, file: file) }
        } else {
            desk.start()
            let arguments = CommandLine.arguments
            if arguments.contains("--debug-mode") {
                desk.navigate(.debug)
            } else if let flag = arguments.firstIndex(of: "--preview-place"), flag + 1 < arguments.count,
                      let index = Int(arguments[flag + 1]), Game.places.indices.contains(index) {
                desk.navigate(.shop)
                desk.preview(Game.places[index])
            }
        }
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        desk?.resetSample()
    }

    func applicationDidResignActive(_ notification: Notification) {
        desk?.resetSample()
        desk?.tick()
        desk?.flush()
    }

    // AppKit can report "last window closed" when an auxiliary window closes
    // while the floating NSPanel is still visible. Only the game panel owns quit.
    func windowWillClose(_ notification: Notification) {
        guard let window = notification.object as? NSWindow, window === panel else { return }
        desk.flush()
        // Let AppKit finish closing the panel before starting termination.
        Task { @MainActor in NSApp.terminate(nil) }
    }

    func applicationWillTerminate(_ notification: Notification) { desk?.stop() }

    private func buildMenus() {
        let bar = NSMenu()
        func menu(_ title: String) -> NSMenu {
            let sub = NSMenu(title: title)
            let item = bar.addItem(withTitle: title, action: nil, keyEquivalent: "")
            item.submenu = sub
            return sub
        }
        let app = menu("Federfuchs")
        app.addItem(withTitle: "Über Federfuchs", action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)), keyEquivalent: "")
        app.addItem(.separator())
        app.addItem(withTitle: "Einstellungen …", action: #selector(settings), keyEquivalent: ",").target = self
        // AppKit compares charactersIgnoringModifiers, which retains Shift.
        let debug = app.addItem(withTitle: "Debug-Modus …", action: #selector(debugMode), keyEquivalent: "D")
        debug.keyEquivalentModifierMask = [.command, .shift]
        debug.target = self
        app.addItem(.separator())
        app.addItem(withTitle: "Federfuchs ausblenden", action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
        app.addItem(withTitle: "Federfuchs beenden", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        let edit = menu("Bearbeiten")
        for (title, selector, shortcut) in [
            ("Widerrufen", "undo:", "z"), ("Ausschneiden", "cut:", "x"), ("Kopieren", "copy:", "c"),
            ("Einsetzen", "paste:", "v"), ("Alles auswählen", "selectAll:", "a")
        ] {
            edit.addItem(withTitle: title, action: NSSelectorFromString(selector), keyEquivalent: shortcut)
        }
        let view = menu("Ansicht")
        for index in 0..<5 {
            let item = view.addItem(withTitle: "Seite \(index + 1)", action: #selector(go(_:)), keyEquivalent: "\(index + 1)")
            item.target = self
            item.tag = index
        }
        view.addItem(.separator())
        view.addItem(withTitle: "Kurz auf den Schreibtisch", action: #selector(toggleFox), keyEquivalent: "d").target = self
        view.addItem(withTitle: "Kompaktansicht", action: #selector(toggleSize), keyEquivalent: "k").target = self
        view.addItem(withTitle: "Timer", action: #selector(timer), keyEquivalent: "t").target = self
        view.addItem(withTitle: "Zählung pausieren", action: #selector(pauseCounting), keyEquivalent: "p").target = self
        let window = menu("Fenster")
        window.addItem(withTitle: "Minimieren", action: #selector(NSWindow.performMiniaturize(_:)), keyEquivalent: "m")
        window.addItem(withTitle: "Schließen", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        NSApp.mainMenu = bar
    }

    func validateMenuItem(_ item: NSMenuItem) -> Bool {
        if item.action == #selector(go(_:)) {
            let valid = desk.pages.indices.contains(item.tag)
            item.isHidden = !valid
            if valid {
                item.title = desk.pages[item.tag].title
                item.state = desk.page == desk.pages[item.tag] ? .on : .off
            }
            return valid
        }
        if item.action == #selector(toggleFox) {
            item.title = desk.fox.outside ? "Zurück ins Atelier" : "Kurz auf den Schreibtisch"
        }
        if item.action == #selector(toggleSize) {
            item.state = desk.compact ? .on : .off
        }
        if item.action == #selector(pauseCounting) {
            item.title = desk.save.paused ? "Weiterzählen" : "Zählung pausieren"
        }
        return true
    }

    @objc private func go(_ item: NSMenuItem) {
        if desk.pages.indices.contains(item.tag) { desk.navigate(desk.pages[item.tag]) }
    }
    @objc private func toggleFox() { desk.fox.toggle() }
    @objc private func toggleSize() { desk.toggleSize() }
    @objc private func settings() { desk.navigate(.settings) }
    @objc private func debugMode() {
        if panel.isMiniaturized { panel.deminiaturize(nil) }
        panel.makeKeyAndOrderFront(nil)
        desk.navigate(.debug)
    }
    @objc private func timer() { desk.navigate(.timer) }
    @objc private func pauseCounting() { desk.save.paused.toggle() }
}

final class DeskPanel: NSPanel {
    var restoreAtelier: (() -> Bool)?

    // A full-size SwiftUI host also covers the title bar. Handle the double
    // click before AppKit starts dragging the mini panel by its background.
    override func sendEvent(_ event: NSEvent) {
        if event.type == .leftMouseDown, event.clickCount == 2, restoreAtelier?() == true { return }
        super.sendEvent(event)
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}
