import AppKit
import FederfuchsKit
import Observation

enum Page: Int, CaseIterable {
    case home, projects, skills, shop, mail, goals, journal, settings, timer, reminders, debug

    var title: String {
        ["Atelier", "Aufträge", "Talente", "Laden", "Post", "Ziele", "Journal", "Einstellungen", "Timer", "Schreiberinnerung", "Debug-Modus"][rawValue]
    }
    var symbol: String {
        ["house.fill", "doc.text.fill", "sparkles", "bag.fill", "envelope.fill",
         "target", "book.closed.fill", "gearshape.fill", "timer", "bell.fill", "ladybug.fill"][rawValue]
    }
}

struct FocusClock: Codable {
    var work = 25
    var rest = 5
    var onBreak = false
    var deadline: Date?
    var paused: Int?
    var duration: Int { (onBreak ? rest : work) * 60 }
    var running: Bool { deadline != nil }
    var phase: String { onBreak ? "Pause" : "Fokus" }

    func remaining(at now: Date) -> Int {
        guard let deadline else { return paused ?? duration }
        return max(0, Int(ceil(deadline.timeIntervalSince(now))))
    }

    func display(at now: Date) -> String {
        let seconds = remaining(at: now)
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }

    mutating func toggle(at now: Date) {
        if running {
            paused = remaining(at: now)
            deadline = nil
        } else {
            deadline = now.addingTimeInterval(TimeInterval(paused ?? duration))
            paused = nil
        }
    }

    mutating func reset() {
        paused = nil
        deadline = nil
    }

    mutating func advance(at now: Date) -> Bool {
        guard let end = deadline, end <= now else { return false }
        reset()
        if !onBreak {
            onBreak = true
            if end.addingTimeInterval(TimeInterval(duration)) > now {
                toggle(at: end)
                return true
            }
        }
        onBreak = false
        return true
    }
}

struct Save: Codable {
    var game = Game()
    var clock = FocusClock()
    var global = false
    var pinned = true
    var paused = false
    // Optional for compatibility with saves made before reminders existed.
    var reminders: ReminderSettings?
}

@Observable
final class Desk {
    var save: Save { didSet { dirty = true } }
    var game: Game {
        get { save.game }
        set { save.game = newValue }
    }
    private var regularSave: Save?
    @ObservationIgnored private var regularDirty = false
    var testingGame: Bool { regularSave != nil }

    // All purchases, new letters, progress and timer changes in a test game
    // live in memory. Quitting in the middle restores the saved game on launch.
    func startTestGame(_ scenario: TestScenario) {
        reminder.reset()
        if regularSave == nil {
            flush()
            regularDirty = dirty
            regularSave = save
        }
        var temporary = Save()
        temporary.pinned = save.pinned
        var options = ReminderSettings()
        options.closeYouTube = false
        temporary.reminders = options
        temporary.game = scenario.game
        save = temporary
        lastActivity = .now
        sleeping = false
        typing = false
        switch scenario {
        case .shop:
            openStore(.places, shelf: 1)
            navigate(.shop)
        case .timer:
            now = .now
            save.clock.deadline = now + 5
            navigate(.timer)
        case .mission, .reward, .mail, .goal:
            navigate(.home)
        }
    }

    func endTestGame() {
        guard let original = regularSave else { return }
        reminder.reset()
        save = original
        dirty = regularDirty
        regularSave = nil
        pinWindow?(save.pinned)
        permitted = save.global && CGPreflightListenEventAccess()
        now = .now
        sleeping = false
        typing = false
        lastActivity = now
        openStore(.places)
        navigate(.home)
        show("Eigener Spielstand wieder aktiv")
    }

    func simulateTyping(_ enabled: Bool) {
        navigate(.home)
        lastActivity = enabled ? .now.addingTimeInterval(2.5) : .now.addingTimeInterval(-10)
        sleeping = !enabled
        typing = enabled
    }

    let fox = WorkspaceFox()
    let reminder: ReminderController
    var reminderSettings: ReminderSettings {
        get { save.reminders ?? ReminderSettings() }
        set {
            reminder.reset()
            save.reminders = newValue
        }
    }
    @ObservationIgnored var panelVisible: () -> Bool = { false }
    @ObservationIgnored var reminderSessionActive: () -> Bool = {
        let session = CGSessionCopyCurrentDictionary() as? [String: Any]
        return session != nil && session?["CGSSessionScreenIsLocked"] as? Bool != true
    }
    var page = Page.home
    var compact = false
    @ObservationIgnored var resize: ((Bool) -> Void)?
    private(set) var category: ShopCategory = .places
    private(set) var shelf = 0
    private(set) var shopJump = 0

    func scrolled(in store: ShopCategory, to section: Int) {
        guard store == category, previewItem == nil, store.sections.indices.contains(section),
              shelf != section else { return }
        shelf = section
    }

    private(set) var previewItem: ShopItem?
    private(set) var furSelection = 0

    func tryFur(_ index: Int) {
        if Game.furs.indices.contains(index) { furSelection = index }
    }

    func preview(_ item: ShopItem) {
        openStore(item.category, shelf: item.index / 4)
        previewItem = item
    }
    func closePreview() { previewItem = nil }

    func openStore(_ category: ShopCategory, shelf: Int = 0) {
        previewItem = nil
        self.category = category
        if category == .furs { furSelection = game.fur }
        self.shelf = category.sections.indices.contains(shelf) ? shelf : 0
        shopJump &+= 1
    }

    var openLetter: Int?
    var now = Date()
    var permitted = false
    var notice: String?
    var storageError: String?
    var typing = false
    var sleeping = false
    var pages: [Page] {
        game.minimalist ? [.home, .goals, .shop, .journal] : [.home, .projects, .skills, .shop, .mail]
    }
    var unread: Int { game.letters.filter { !$0.read }.count }
    var globalActive: Bool { save.global && permitted }
    @ObservationIgnored var pinWindow: ((Bool) -> Void)?
    @ObservationIgnored private var lastActivity = Date()
    @ObservationIgnored private var noticeEnd = Date.distantPast
    @ObservationIgnored private var lastSave = Date.distantPast
    @ObservationIgnored private var lastPermissionCheck = Date.distantPast
    @ObservationIgnored private var dirty = false
    @ObservationIgnored private var writable = true
    @ObservationIgnored private let file: URL
    @ObservationIgnored private var pulse: Timer?
    @ObservationIgnored private var localMonitor: Any?
    @ObservationIgnored private var baseline: UInt32?

    init(file: URL, browsers: BrowserAccess = BrowserAccess()) {
        reminder = ReminderController(browsers: browsers)
        self.file = file
        save = Save()
        guard FileManager.default.fileExists(atPath: file.path) else { return }
        do {
            save = try JSONDecoder().decode(Save.self, from: Data(contentsOf: file))
            dirty = false
        } catch {
            writable = false
            storageError = "Spielstand nicht lesbar. Die Datei bleibt unverändert."
        }
    }

    func flush() {
        guard dirty, writable, !testingGame else { return }
        do {
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(save).write(to: file, options: .atomic)
            dirty = false
            lastSave = Date()
            storageError = nil
        } catch {
            storageError = "Speichern fehlgeschlagen. Bitte Speicherplatz prüfen."
            lastSave = Date()
        }
    }

    func show(_ message: String) {
        notice = message
        noticeEnd = Date().addingTimeInterval(2.5)
    }

    func toggleSize() {
        if !compact { navigate(.home) }
        compact.toggle()
        resize?(compact)
    }

    func navigate(_ destination: Page) {
        if compact { toggleSize() }
        if destination != .home { reminder.reset() }
        previewItem = nil
        page = destination
        openLetter = nil
        notice = nil
        baseline = nil
    }

    func changeMode(_ minimal: Bool) {
        game.minimalist = minimal
        navigate(minimal && game.active == nil ? .goals : .home)
    }

    func setPinned(_ value: Bool) {
        save.pinned = value
        pinWindow?(value)
    }

    func setGlobal(_ value: Bool) {
        baseline = nil
        save.global = value
        if value && !CGPreflightListenEventAccess() {
            _ = CGRequestListenEventAccess()
        }
        permitted = value && CGPreflightListenEventAccess()
    }

    func start() {
        if save.global { permitted = CGPreflightListenEventAccess() }
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            MainActor.assumeIsolated {
                if let self, self.page == .home, !event.modifierFlags.contains(.command),
                   !event.isARepeat, NSApp.keyWindow?.attachedSheet == nil {
                    self.count(1)
                }
            }
            return event
        }
        let timer = Timer(timeInterval: 0.15, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
        timer.tolerance = 0.03
        RunLoop.main.add(timer, forMode: .common)
        pulse = timer
    }

    func stop() {
        reminder.reset()
        fox.stop()
        pulse?.invalidate()
        if let localMonitor { NSEvent.removeMonitor(localMonitor) }
        flush()
    }

    // Read only the aggregate number of key-downs. No event objects or text
    // from other apps enter Federfuchs. Never count before opt-in or on resume.
    func resetSample() { baseline = nil }

    func sample(_ current: UInt32) {
        defer { baseline = current }
        guard let previous = baseline, current > previous, current - previous <= 200 else { return }
        count(Int(current - previous))
    }

    func tick() {
        let time = Date()
        if save.global && time.timeIntervalSince(lastPermissionCheck) > (permitted ? 5 : 1) {
            permitted = CGPreflightListenEventAccess()
            lastPermissionCheck = time
        }
        let trackActivity = reminder.manual || (!save.paused && game.reward == nil && game.active != nil)
        if globalActive && !NSApp.isActive && trackActivity {
            let current = CGEventSource.counterForEventType(.combinedSessionState, eventType: .keyDown)
            if current != baseline {
                let session = CGSessionCopyCurrentDictionary() as? [String: Any]
                if session?["CGSSessionScreenIsLocked"] as? Bool == true {
                    baseline = nil
                } else {
                    sample(current)
                }
            }
        } else {
            baseline = nil
        }
        let idle = time.timeIntervalSince(lastActivity)
        if idle > 0.55 && typing { typing = false }
        if idle > 9 && !sleeping { sleeping = true }
        if notice != nil && time >= noticeEnd { notice = nil }
        if save.clock.running {
            if time.timeIntervalSince(now) > 0.45 { now = time }
            if let end = save.clock.deadline, time >= end, save.clock.advance(at: time) {
                NSSound(named: "Glass")?.play()
                show(save.clock.onBreak ? "Zeit für eine Pause!" : "Pause vorbei. Bereit für die nächste Runde?")
            }
        }
        var options = reminderSettings
        if testingGame { options.closeYouTube = false }
        reminder.tick(at: time, settings: options, eligible: canRemind)
        fox.synchronize()
        if !testingGame && dirty && time.timeIntervalSince(lastSave) > 2 { flush() }
    }

    private var canRemind: Bool {
        guard page == .home else { return false }
        if reminder.manual {
            guard panelVisible() else { return false }
        } else {
            guard !save.paused, game.active != nil, game.reward == nil, !save.clock.onBreak,
                  panelVisible(), NSApp.isActive || globalActive else { return false }
            guard Date().timeIntervalSince(lastActivity) >= reminderSettings.delay else { return true }
        }
        return reminderSessionActive()
    }

    func count(_ n: Int) {
        guard n > 0 else { return }
        fox.recall()
        if reminder.manual || reminder.previewing { reminder.reset() }
        guard !save.paused, game.reward == nil, game.active != nil else { return }
        lastActivity = Date()
        reminder.wrote(at: lastActivity)
        if !typing { typing = true }
        if sleeping { sleeping = false }
        for _ in 0..<n {
            game.typeKey()
            if game.reward != nil {
                reminder.reset()
                flush()
                if page != .home { show("Geschafft! Im Atelier wartet dein Abschluss.") }
                return
            }
        }
    }

    func toggleTimer() {
        now = Date()
        save.clock.toggle(at: now)
    }
}
