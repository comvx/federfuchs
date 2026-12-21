import CoreGraphics
import Foundation
import Testing
import FederfuchsKit
@testable import Federfuchs

private func pixels(_ scene: StudioScene, at frame: Int) throws -> Data {
    let image = scene.frameImage(frame)
    try #require(image.width == 220 && image.height == 111)
    let bytes = try #require(image.dataProvider?.data)
    return bytes as Data
}

@Test func everyShopPlaceIsDistinctAndAnimated() throws {
    var seen = Set<Data>()
    for place in Game.places {
        let scene = StudioScene(place: place.index, outfit: 0, sleeping: false, typing: false, away: true)
        let original = try pixels(scene, at: 0)
        let added = seen.insert(original)
        #expect(added.inserted, "Duplicate scene for \(place.title)")
        let later = try [1, 3, 11, 35, 3_287_400_007, 6_832_811_311].map { try pixels(scene, at: $0) }
        #expect(later.contains { $0 != original }, "Missing ambient animation for \(place.title)")
        let empty = StudioScene(place: place.index, outfit: 4, sleeping: true, typing: true, reminding: true,
                                away: true, fur: 5)
        #expect(try pixels(empty, at: 0) == original)
        let occupied = StudioScene(place: place.index, outfit: 4, sleeping: false, typing: true, fur: 5, machine: 3)
        #expect(try pixels(occupied, at: 0) != original)
    }
    #expect(seen.count == Game.places.count)
}

@Test func badLocationFallsBackToTheStudio() throws {
    let expected = try pixels(StudioScene(place: 0, outfit: 0, sleeping: false, typing: false), at: 15)
    for place in [-1, Game.places.count, Int.max] {
        let scene = StudioScene(place: place, outfit: 0, sleeping: false, typing: false)
        #expect(try pixels(scene, at: 15) == expected)
    }
}
