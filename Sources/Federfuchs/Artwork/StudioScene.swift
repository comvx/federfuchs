import SwiftUI
import FederfuchsKit

/// A 220 × 111 sprite canvas. Nearest-neighbour scaling keeps the artwork crisp
/// in both the companion panel and the much smaller wardrobe thumbnails.
struct StudioScene: View {
    let place: Int
    let outfit: Int
    let sleeping: Bool
    let typing: Bool
    var reminding: Bool = false
    var away: Bool = false
    var fur: Int = 0
    var machine: Int = 0
    var compact = false
    @State private var raisedAt = Date()
    @State private var typingBegan = Date()
    @State private var settled = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let raising = reminding && !settled && !away
        let step = raising ? 1.0 / 24 : typing && !away ? 1.0 / 12 : 0.25
        TimelineView(.periodic(from: .now, by: reduceMotion ? 3600 : step)) { timeline in
            // The landscape has its own clock so it doesn't jump on every keystroke.
            let ambient = reduceMotion ? 0 : Int(timeline.date.timeIntervalSinceReferenceDate * 4)
            let motion = motionFrame(timeline.date, ambient: ambient)
            Image(decorative: frameImage(motion, ambient: ambient), scale: 2)
                .interpolation(.none)
                .resizable()
        }
        .onChange(of: typing) { _, active in
            if active { typingBegan = .now }
        }
        .task(id: reminding) {
            raisedAt = .now
            settled = false
            guard reminding, !reduceMotion else { return }
            try? await Task.sleep(for: .milliseconds(1_400))
            if !Task.isCancelled { settled = true }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(activityLabel)
    }

    private func motionFrame(_ time: Date, ambient: Int) -> Int {
        if reminding {
            if settled || reduceMotion { return DesktopFox.strikeCount - 1 }
            return min(DesktopFox.strikeCount - 1, max(0, Int(time.timeIntervalSince(raisedAt) * 24)))
        }
        if typing && !reduceMotion { return max(0, Int(time.timeIntervalSince(typingBegan) * 12)) }
        return ambient
    }

    private var activityLabel: String {
        if away { return "Der Fuchs ist unterwegs" }
        if reminding { return "Der Fuchs schwingt eine Peitsche und erinnert ans Schreiben" }
        if sleeping { return "Der Fuchs schläft" }
        return typing ? "Der Fuchs tippt" : "Der Fuchs ist wach"
    }

    private static var backgrounds: [Int: Pixels] = [:]

    func frameImage(_ frame: Int, ambient: Int? = nil) -> CGImage {
        let location = Game.places.indices.contains(place) ? place : 0
        if Self.backgrounds[location] == nil {
            let scene = Pixels()
            scene.room(location)
            Self.backgrounds[location] = scene
        }
        let scene = Pixels()
        scene.buffer = Self.backgrounds[location]!.buffer
        scene.ambient(location, ambient ?? frame)
        if away {
            scene.typewriter(0, machine: machine)
            return scene.image()
        }
        scene.coat = FoxCoat.at(fur)
        if reminding {
            scene.compactStrike = compact
            scene.reminderFox(outfit, frame)
        } else {
            scene.fox(outfit, sleeping, typing, frame)
        }
        scene.typewriter(typing && !reminding ? frame : 0, machine: machine)
        scene.paws(typing && !reminding, frame, reminding: reminding)
        return scene.image()
    }
}
