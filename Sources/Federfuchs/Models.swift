import AppKit
import FederfuchsKit
import Observation

enum Page: Int, CaseIterable {
    case home, projects, skills, shop, mail, goals, journal, settings, timer

    var title: String {
        ["Atelier", "Aufträge", "Talente", "Laden", "Post", "Ziele", "Journal", "Einstellungen", "Timer"][rawValue]
    }
    var symbol: String {
        ["house.fill", "doc.text.fill", "sparkles", "bag.fill", "envelope.fill",
         "target", "book.closed.fill", "gearshape.fill", "timer"][rawValue]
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
}

@Observable
final class Desk {
    var save: Save { didSet { dirty = true } }
    var game: Game {
        get { save.game }
        set { save.game = newValue }
    }
    var page = Page.home
    var compact = false
    @ObservationIgnored var resize: ((Bool) -> Void)?
    var outfits = false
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

    init(file: URL) {
        self.file = file
        save = Save()
        guard FileManager.default.fileExists(atPath: file.path) else { return }
        do {
            save = try JSONDecoder().decode(Save.self, from: Data(contentsOf: file))
        } catch {
            writable = false
            storageError = "Spielstand nicht lesbar. Die Datei bleibt unverändert."
        }
    }

    func flush() {
        guard dirty, writable else { return }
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
        if globalActive && !NSApp.isActive && !save.paused && game.reward == nil && game.active != nil {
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
        if dirty && time.timeIntervalSince(lastSave) > 2 { flush() }
    }

    func count(_ n: Int) {
        guard !save.paused, game.reward == nil, game.active != nil else { return }
        lastActivity = Date()
        if !typing { typing = true }
        if sleeping { sleeping = false }
        for _ in 0..<n {
            game.typeKey()
            if game.reward != nil {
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
