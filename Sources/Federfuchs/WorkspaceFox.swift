import AppKit
import Observation

/// Coordinates the single fox shared by the room and the desktop.
@Observable
final class WorkspaceFox {
    private enum Trip { case inside, visit, returning, strike }
    private var trip = Trip.inside
    var outside: Bool { trip != .inside }
    @ObservationIgnored private weak var desk: Desk?
    @ObservationIgnored private weak var room: NSWindow?
    @ObservationIgnored private var motion: Task<Void, Never>?
    @ObservationIgnored private var position = CGPoint.zero
    @ObservationIgnored private var right = true
    @ObservationIgnored private var reduced = false
    @ObservationIgnored private let actor = ActorView(frame: CGRect(x: 0, y: 0, width: 330, height: 225)) // grid: ok 1.5x sprite
    @ObservationIgnored private let marker = TabMarker(frame: CGRect(x: 0, y: 0, width: 152, height: 40))
    @ObservationIgnored private(set) var spritePanel: FloatingSprite?
    @ObservationIgnored private(set) var markerPanel: FloatingSprite?

    func install(desk: Desk, panel: NSWindow) {
        self.desk = desk
        room = panel
        desk.reminder.visit = TabVisit(
            approach: { [weak self] tab in await self?.approach(tab) },
            retreat: { [weak self] in await self?.retreat() }
        )
    }

    // The studio is home. A reminder alone never opens a desktop window.
    // The paw allows a brief, stationary visit next to the panel.
    func toggle() {
        guard let room, let desk else { return }
        if trip == .strike {
            desk.reminder.reset()
            stop()
            return
        }
        guard !outside else { recall(); return }
        if desk.page != .home { desk.navigate(.home) }
        if desk.reminder.visible { desk.reminder.reset() }
        reduced = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        let start = home(in: room)
        let end = nextTo(room)
        position = start
        trip = .visit
        motion = Task { [weak self] in
            guard let self else { return }
            await self.travel(from: start, to: end, whip: false)
            guard !Task.isCancelled else { return }
            let facing = end.x < room.frame.midX
            self.draw(.idle, at: end, right: facing, whip: false)
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled else { return }
            if !self.reduced {
                self.draw(.blink, at: end, right: facing, whip: false)
                try? await Task.sleep(for: .milliseconds(120))
                guard !Task.isCancelled else { return }
                self.draw(.idle, at: end, right: facing, whip: false)
            }
            try? await Task.sleep(for: .seconds(1))
            if !Task.isCancelled { self.recall() }
        }
    }

    func recall() {
        guard trip == .visit, let room else { return }
        motion?.cancel()
        trip = .returning
        motion = Task { [weak self] in
            guard let self else { return }
            await self.travel(from: self.position, to: self.home(in: room), whip: false)
            if !Task.isCancelled { self.stop() }
        }
    }

    func stop() {
        motion?.cancel()
        motion = nil
        spritePanel?.orderOut(nil)
        markerPanel?.orderOut(nil)
        desk?.reminder.away = false
        trip = .inside
    }

    func synchronize() {
        guard outside, let desk, let room else { return }
        if NSApp.isHidden || room.isMiniaturized || !room.isVisible || desk.page != .home {
            if trip == .strike { desk.reminder.reset() }
            stop()
        } else if trip == .visit && desk.reminder.visible {
            recall()
        }
    }

    private func home(in window: NSWindow) -> CGPoint {
        let frame = window.frame
        let compact = desk?.compact == true
        return CGPoint(x: frame.minX + (compact ? 124 : 160), y: frame.maxY - (compact ? 190 : 230))
    }

    private func nextTo(_ window: NSWindow) -> CGPoint {
        let area = window.screen?.visibleFrame ?? window.frame
        let edge = window.frame.midX < area.midX ? window.frame.maxX + 96 : window.frame.minX - 96
        let height = max(area.minY + 36, min(area.maxY - 176, home(in: window).y - 56))
        return CGPoint(x: max(area.minX + 96, min(area.maxX - 96, edge)), y: height)
    }

    private func draw(_ pose: DesktopPose, at point: CGPoint, right: Bool, whip: Bool) {
        if spritePanel == nil { spritePanel = FloatingSprite(actor) }
        guard let panel = spritePanel else { return }
        position = point
        self.right = right
        let foot = ActorView.pivot(right: right)
        let bottom = CGPoint(x: (point.x - foot.x).rounded(), y: (point.y - foot.y).rounded())
        let frame = ActorView.Frame(outfit: desk?.game.outfit ?? 0, fur: desk?.game.fur ?? 0, pose: pose, whip: whip)
        let changed = actor.right != right || actor.sprite != frame
        actor.right = right
        actor.sprite = frame
        if panel.frame.origin != bottom { panel.setFrameOrigin(bottom) }
        if changed || !panel.isVisible { actor.needsDisplay = true }
        if !panel.isVisible { panel.orderFrontRegardless() }
    }

    /// One short hop directly to the target. Never patrol the desktop.
    private func travel(from start: CGPoint, to end: CGPoint, whip: Bool) async {
        let facing = end.x >= start.x
        if !reduced {
            let dx = end.x - start.x
            let dy = end.y - start.y
            let distance = hypot(dx, dy)
            let arc = min(112, max(28, distance * 0.16))
            await animate(seconds: min(0.48, 0.21 + distance / 2400)) { t in
                let feet = CGPoint(x: start.x + dx * t, y: start.y + dy * t + 4 * arc * t * (1 - t))
                self.draw(.jump, at: feet, right: facing, whip: whip)
            }
        }
        guard !Task.isCancelled else { return }
        draw(.land, at: end, right: facing, whip: whip)
        try? await Task.sleep(for: .milliseconds(56))
    }

    private func animate(seconds: Double, draw: (Double) -> Void) async {
        let start = ProcessInfo.processInfo.systemUptime
        while !Task.isCancelled {
            let t = min(1, (ProcessInfo.processInfo.systemUptime - start) / seconds)
            draw(t)
            if t == 1 { return }
            try? await Task.sleep(for: .milliseconds(16))
        }
    }

    private func approach(_ tab: TabLocation) async {
        guard let room, let desk, !Task.isCancelled else { return }
        let aim = await TabAim.resolve(tab, near: room)
        guard !Task.isCancelled else { return }
        motion?.cancel()
        motion = nil
        reduced = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        let start = outside ? position : home(in: room)
        trip = .strike
        desk.reminder.away = true
        let facing = aim.point.x >= aim.screen.midX
        let feet = ActorView.feet(atImpact: aim.point, right: facing)
        if aim.badge {
            if markerPanel == nil { markerPanel = FloatingSprite(marker) }
            marker.closeOnRight = facing
            marker.needsDisplay = true
            markerPanel?.setFrameOrigin(CGPoint(x: aim.point.x - marker.closePoint.x, y: aim.point.y - marker.closePoint.y))
            markerPanel?.orderFrontRegardless()
        }
        await travel(from: start, to: feet, whip: true)
        if !reduced {
            for index in 0..<DesktopFox.contact where !Task.isCancelled {
                draw(.strike(index), at: feet, right: facing, whip: true)
                try? await Task.sleep(for: .milliseconds(DesktopFox.strikeMilliseconds[index]))
            }
        }
        guard !Task.isCancelled else { return }
        draw(.strike(DesktopFox.contact), at: feet, right: facing, whip: true)
        actor.displayIfNeeded()
    }

    private func retreat() async {
        guard trip == .strike else { return }
        if !Task.isCancelled {
            try? await Task.sleep(for: .milliseconds(DesktopFox.strikeMilliseconds[DesktopFox.contact]))
            markerPanel?.orderOut(nil)
            if !reduced {
                for index in (DesktopFox.contact + 1)..<DesktopFox.strikeCount where !Task.isCancelled {
                    draw(.strike(index), at: position, right: right, whip: true)
                    try? await Task.sleep(for: .milliseconds(DesktopFox.strikeMilliseconds[index]))
                }
            }
        }
        markerPanel?.orderOut(nil)
        if let room, !Task.isCancelled {
            await travel(from: position, to: home(in: room), whip: false)
        }
        if trip == .strike { stop() }
    }
}
