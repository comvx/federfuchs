import AppKit
import ApplicationServices

struct TabAim {
    let point: CGPoint
    let screen: CGRect
    let badge: Bool

    // Browser bounds are in global top-left coordinates. AppKit windows
    // use a bottom-left origin on the primary display, even across displays.
    static func resolve(_ tab: TabLocation, near panel: NSWindow) async -> TabAim {
        let fallback = panel.screen?.visibleFrame ?? panel.frame
        guard tab.frontWindow, tab.pid > 0,
              NSWorkspace.shared.frontmostApplication?.processIdentifier == tab.pid,
              let bounds = tab.windowBounds, let primary = NSScreen.screens.first else {
            return floating(near: panel.frame, in: fallback)
        }
        let primaryTop = primary.frame.maxY
        let precise = await TabGeometry.closePoint(for: tab, bounds: bounds)
        let topPoint = precise ?? estimate(tab, bounds: bounds)
        let point = CGPoint(x: topPoint.x, y: primaryTop - topPoint.y)
        guard let screen = NSScreen.screens.first(where: { $0.frame.contains(point) }) else {
            return floating(near: panel.frame, in: fallback)
        }
        return TabAim(point: point, screen: screen.visibleFrame, badge: false)
    }

    // Never click this position. It only directs the drawing if the tab
    // strip isn't exposed to accessibility or the layout is nonstandard.
    static func estimate(_ tab: TabLocation, bounds: CGRect) -> CGPoint {
        let count = CGFloat(max(tab.tabCount, 1))
        switch tab.browser {
        case .chrome:
            let width = max(1, min(244, (bounds.width - 164) / count))
            let x = min(bounds.maxX - 20, bounds.minX + 82 + CGFloat(tab.index + 1) * width - min(19, width / 2))
            return CGPoint(x: x, y: bounds.minY + 22)
        case .safari:
            return CGPoint(x: bounds.minX + bounds.width * CGFloat(tab.index) / count + 18, y: bounds.minY + 67)
        }
    }

    // A background, minimized or demo tab has no visible close button.
    // Give it a temporary marker on the same desktop as the fox.
    static func floating(near panel: CGRect, in screen: CGRect) -> TabAim {
        let right = panel.midX < screen.midX
        let x = right ? min(screen.maxX - 84, panel.maxX + 408) : max(screen.minX + 84, panel.minX - 408)
        let y = min(screen.maxY - 64, max(panel.maxY + 40, screen.midY + 100))
        return TabAim(point: CGPoint(x: x, y: y), screen: screen, badge: true)
    }
}

/// Use just geometry when the app already has macOS accessibility access.
/// Never ask for it. No page content, window titles or tab labels are read.
nonisolated private enum TabGeometry {
    @concurrent static func closePoint(for tab: TabLocation, bounds: CGRect) async -> CGPoint? {
        guard AXIsProcessTrusted() else { return nil }
        let app = AXUIElementCreateApplication(tab.pid)
        AXUIElementSetMessagingTimeout(app, 0.1)
        guard let window = value(app, kAXFocusedWindowAttribute), CFGetTypeID(window) == AXUIElementGetTypeID() else {
            return nil
        }
        let focused = window as! AXUIElement
        guard let rect = frame(focused), abs(rect.minX - bounds.minX) < 8,
              abs(rect.minY - bounds.minY) < 8 else { return nil }
        let deadline = ContinuousClock.now + .milliseconds(250)
        var pending = [focused]
        var found: [CGRect] = []
        var visited = 0
        while let node = pending.popLast(), visited < 300, ContinuousClock.now < deadline, !Task.isCancelled {
            visited += 1
            guard let role = value(node, kAXRoleAttribute) as? String else { continue }
            if role == "AXTab" || role == "AXRadioButton" {
                guard role == "AXTab" || (value(node, kAXSubroleAttribute) as? String) == "AXTabButton",
                      let r = frame(node), r.minY < bounds.minY + 112, r.width > 8 else { continue }
                found.append(r)
            } else if ["AXWindow", "AXTabGroup", "AXGroup", "AXToolbar", "AXScrollArea", "AXSplitGroup"].contains(role),
                      let children = value(node, kAXChildrenAttribute) as? [AXUIElement] {
                pending.append(contentsOf: children.reversed())
            }
        }
        guard found.count == tab.tabCount, found.indices.contains(tab.index) else { return nil }
        let target = found.sorted { $0.minX < $1.minX }[tab.index]
        let inset = min(17, target.width / 2)
        return CGPoint(x: tab.browser == .chrome ? target.maxX - inset : target.minX + inset, y: target.midY)
    }

    private static func value(_ node: AXUIElement, _ key: String) -> CFTypeRef? {
        var result: CFTypeRef?
        guard AXUIElementCopyAttributeValue(node, key as CFString, &result) == .success else { return nil }
        return result
    }

    private static func frame(_ node: AXUIElement) -> CGRect? {
        guard let pos = value(node, kAXPositionAttribute), let size = value(node, kAXSizeAttribute),
              CFGetTypeID(pos) == AXValueGetTypeID(), CFGetTypeID(size) == AXValueGetTypeID() else { return nil }
        var rect = CGRect.zero
        guard AXValueGetValue(pos as! AXValue, .cgPoint, &rect.origin),
              AXValueGetValue(size as! AXValue, .cgSize, &rect.size) else { return nil }
        return rect
    }
}
