import AppKit

/// A small, click-through sprite window. It never activates the app or
/// takes the keyboard away from the editor when it moves across displays.
final class FloatingSprite: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
    override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect { frameRect }

    init(_ view: NSView) {
        super.init(contentRect: view.bounds, styleMask: [.borderless, .nonactivatingPanel],
                   backing: .buffered, defer: false)
        isReleasedWhenClosed = false
        hidesOnDeactivate = false
        ignoresMouseEvents = true
        isOpaque = false
        isExcludedFromWindowsMenu = true
        hasShadow = false
        backgroundColor = .clear
        animationBehavior = .none
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        level = .statusBar
        contentView = view
    }
}

final class ActorView: NSView {
    struct Frame: Hashable {
        let outfit: Int
        let fur: Int
        let pose: DesktopPose
        let whip: Bool
    }

    private var cache: [Frame: CGImage] = [:]
    var sprite: Frame?
    var right = true
    static let scale: CGFloat = 1.5

    static func pivot(right: Bool) -> CGPoint {
        CGPoint(x: (right ? DesktopFox.pivot.x : 220 - DesktopFox.pivot.x) * scale,
                y: (150 - DesktopFox.pivot.y) * scale)
    }

    static func feet(atImpact point: CGPoint, right: Bool) -> CGPoint {
        let reach = (DesktopFox.impact.x - DesktopFox.pivot.x) * scale
        let height = (DesktopFox.pivot.y - DesktopFox.impact.y) * scale
        return CGPoint(x: point.x + (right ? -reach : reach), y: point.y - height)
    }

    override func draw(_ dirtyRect: NSRect) {
        guard let sprite, let context = NSGraphicsContext.current?.cgContext else { return }
        let frame: CGImage
        if let hit = cache[sprite] {
            frame = hit
        } else {
            frame = DesktopFox.image(outfit: sprite.outfit, pose: sprite.pose, carryingWhip: sprite.whip, fur: sprite.fur)
            if cache.count >= 64 { cache.removeAll(keepingCapacity: true) }
            cache[sprite] = frame
        }
        context.clear(bounds)
        context.interpolationQuality = .none
        context.saveGState()
        if !right {
            context.translateBy(x: bounds.width, y: 0)
            context.scaleBy(x: -1, y: 1)
        }
        context.setShadow(offset: CGSize(width: 0, height: -2), blur: 3, // grid: ok shadow below pixel silhouette
                          color: NSColor.black.withAlphaComponent(0.22).cgColor)
        context.draw(frame, in: bounds)
        context.restoreGState()
    }
}

/// A visual stand-in only for a hidden tab or an explicit preview. Its X
/// has no input handler. Actual closing uses the verified address in BrowserTabs.
final class TabMarker: NSView {
    var closeOnRight = true
    var closePoint: CGPoint { CGPoint(x: closeOnRight ? bounds.width - 20 : 20, y: bounds.midY) }

    override func draw(_ dirtyRect: NSRect) {
        let rect = bounds.insetBy(dx: 2, dy: 2)
        let path = NSBezierPath(roundedRect: rect, xRadius: 10, yRadius: 10)
        NSColor(calibratedRed: 1, green: 0.97, blue: 0.91, alpha: 1).setFill()
        path.fill()
        let ink = NSColor(calibratedRed: 0.26, green: 0.17, blue: 0.15, alpha: 1)
        ink.setStroke()
        path.lineWidth = 2
        path.stroke()
        let iconX: CGFloat = closeOnRight ? 16 : 40
        let tile = NSRect(x: iconX, y: bounds.midY - 8, width: 24, height: 16)
        NSColor.systemRed.setFill()
        NSBezierPath(roundedRect: tile, xRadius: 4, yRadius: 4).fill()
        let play = NSBezierPath()
        play.move(to: CGPoint(x: tile.midX - 3, y: tile.midY - 4))
        play.line(to: CGPoint(x: tile.midX + 4, y: tile.midY))
        play.line(to: CGPoint(x: tile.midX - 3, y: tile.midY + 4))
        play.close()
        NSColor.white.setFill()
        play.fill()
        ("YouTube" as NSString).draw(at: CGPoint(x: iconX + 32, y: bounds.midY - 8),
                                    withAttributes: [.font: NSFont.boldSystemFont(ofSize: 13), .foregroundColor: ink])
        let cross = NSBezierPath()
        for sign: CGFloat in [-1, 1] {
            cross.move(to: CGPoint(x: closePoint.x - 4, y: closePoint.y - 4 * sign))
            cross.line(to: CGPoint(x: closePoint.x + 4, y: closePoint.y + 4 * sign))
        }
        cross.lineWidth = 2
        cross.stroke()
    }
}
