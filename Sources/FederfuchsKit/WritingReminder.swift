import Foundation

public struct ReminderSettings: Codable, Equatable, Sendable {
    public var enabled = true
    public var minutes = 5
    public var closeYouTube = true
    public init() {}

    public var delay: TimeInterval { TimeInterval(min(60, max(1, minutes)) * 60) }
}

/// One reminder per stretch of inactivity. Launching or returning from a break
/// never arms a countdown. The next counted keystroke does.
public struct WritingReminder: Sendable {
    public enum Stage: Equatable, Sendable {
        case quiet
        case waving
        case warning(Int)
        case closing
    }

    public static let warningSeconds = 15
    public private(set) var stage: Stage = .quiet
    private var lastInput: Date?
    private var warningBegan: Date?
    private var lastUpdate: Date?

    public init() {}

    public mutating func reset() { self = Self() }

    public mutating func wrote(at date: Date) {
        reset()
        lastInput = date
    }

    public mutating func update(at date: Date, settings: ReminderSettings, eligible: Bool) {
        guard settings.enabled, eligible, let lastInput, date >= lastInput else {
            reset()
            return
        }
        if let lastUpdate, date < lastUpdate || date.timeIntervalSince(lastUpdate) > 5 {
            // A suspended app must never catch up on a missed countdown.
            reset()
            return
        }
        lastUpdate = date
        guard date.timeIntervalSince(lastInput) >= settings.delay else { return }
        if stage == .quiet {
            if settings.closeYouTube {
                warningBegan = date
            } else {
                stage = .waving
            }
        }
        guard let warningBegan else { return }
        let seconds = Self.warningSeconds - Int(date.timeIntervalSince(warningBegan))
        if !settings.closeYouTube {
            self.warningBegan = nil
            stage = .waving
        } else if seconds > 0 {
            stage = .warning(seconds)
        } else {
            self.warningBegan = nil
            stage = .closing
        }
    }

    /// Only a direct, confirmed action in Debug may skip the countdown.
    public mutating func closeNow() {
        guard case .warning = stage else { return }
        warningBegan = nil
        stage = .closing
    }

    public mutating func finished() {
        if stage == .closing { stage = .waving }
    }
}

public enum YouTubePage {
    /// Match the actual video site, not text in a query, another host,
    /// Music, or a creator's Studio editing session.
    public static func matches(_ address: String) -> Bool {
        guard let url = URLComponents(string: address),
              let scheme = url.scheme?.lowercased(), ["https", "http"].contains(scheme),
              url.user == nil, url.password == nil,
              let host = url.host?.lowercased() else { return false }
        switch host {
        case "youtube.com", "www.youtube.com", "m.youtube.com", "youtu.be", "www.youtu.be":
            return true
        default:
            return false
        }
    }
}
