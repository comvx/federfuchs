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
    @State private var raisedAt = Date()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let step = typing || reminding ? 0.12 : 0.25
        TimelineView(.periodic(from: .now, by: reduceMotion ? 3600 : step)) { timeline in
            let elapsed = reminding ? max(0, timeline.date.timeIntervalSince(raisedAt)) : timeline.date.timeIntervalSinceReferenceDate
            let frame = reduceMotion ? (reminding ? 6 : 0) : Int(elapsed / step)
            Image(decorative: frameImage(frame), scale: 2)
                .interpolation(.none)
                .resizable()
        }
        .onChange(of: reminding) { _, active in
            if active { raisedAt = .now }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(activityLabel)
    }

    private var activityLabel: String {
        if away { return "Der Fuchs ist unterwegs" }
        if reminding { return "Der Fuchs schwingt eine Peitsche und erinnert ans Schreiben" }
        if sleeping { return "Der Fuchs schläft" }
        return typing ? "Der Fuchs tippt" : "Der Fuchs ist wach"
    }

    private static var backgrounds: [Int: Pixels] = [:]

    func frameImage(_ frame: Int) -> CGImage {
        let location = Game.places.indices.contains(place) ? place : 0
        if Self.backgrounds[location] == nil {
            let scene = Pixels()
            scene.room(location)
            Self.backgrounds[location] = scene
        }
        let scene = Pixels()
        scene.buffer = Self.backgrounds[location]!.buffer
        scene.ambient(location, frame)
        if away {
            scene.typewriter(0, machine: machine)
            return scene.image()
        }
        scene.coat = FoxCoat.at(fur)
        scene.fox(outfit, sleeping, typing, frame, reminding: reminding)
        scene.typewriter(typing ? frame : 0, machine: machine)
        scene.paws(typing, frame, reminding: reminding)
        return scene.image()
    }
}
