import SwiftUI

/// A 220 × 111 sprite canvas. Nearest-neighbour scaling keeps the artwork crisp
/// in both the companion panel and the much smaller wardrobe thumbnails.
struct StudioScene: View {
    let place: Int
    let outfit: Int
    let sleeping: Bool
    let typing: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.periodic(from: .now, by: reduceMotion ? 3600 : (typing ? 0.12 : 0.25))) { timeline in
            let frame = reduceMotion ? 0 : Int(timeline.date.timeIntervalSinceReferenceDate / (typing ? 0.12 : 0.25))
            Image(decorative: frameImage(frame), scale: 2)
                .interpolation(.none)
                .resizable()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(sleeping ? "Der Fuchs schläft" : typing ? "Der Fuchs tippt" : "Der Fuchs ist wach")
    }

    private static var backgrounds: [Int: Pixels] = [:]

    private func frameImage(_ frame: Int) -> CGImage {
        let location = (0...3).contains(place) ? place : 0
        if Self.backgrounds[location] == nil {
            let scene = Pixels()
            scene.room(location)
            Self.backgrounds[location] = scene
        }
        let scene = Pixels()
        scene.buffer = Self.backgrounds[location]!.buffer
        scene.ambient(location, frame)
        scene.fox(outfit, sleeping, typing, frame)
        scene.typewriter(typing ? frame : 0)
        scene.paws(typing, frame)
        return scene.image()
    }
}
