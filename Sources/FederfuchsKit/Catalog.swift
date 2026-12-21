import Foundation

public struct Project: Identifiable, Codable, Equatable, Sendable {
    public let id: Int
    public let title: String
    public let words: Int
    public let pay: Int
    public let scope: Int
}

public enum Skill: String, Codable, CaseIterable, Sendable {
    case speed, quality, scope

    public var title: String {
        switch self {
        case .speed: "Tipptempo"
        case .quality: "Schreibqualität"
        case .scope: "Projektumfang"
        }
    }

    public var detail: String {
        switch self {
        case .speed: "Ein Anschlag weniger pro Wort"
        case .quality: "25 % mehr Grundlohn pro Stufe"
        case .scope: "Größere Aufträge freischalten"
        }
    }
}

public struct ShopItem: Identifiable, Equatable, Sendable {
    public var id: String { (place ? "place-" : "outfit-") + String(index) }
    public let title: String
    public let place: Bool
    public let index: Int
    public let price: Int?
}

public struct Letter: Identifiable, Codable, Equatable, Sendable {
    public let id: Int
    public let sender: String
    public let title: String
    public let body: String
    public internal(set) var read = false
}

extension Game {
    public static let projects = [
        Project(id: 1, title: "Flaschenpost", words: 50, pay: 30, scope: 1),
        Project(id: 2, title: "Waldgeflüster", words: 120, pay: 75, scope: 1),
        Project(id: 3, title: "Die Mooszeitung", words: 250, pay: 165, scope: 2),
        Project(id: 4, title: "Brief an den Mond", words: 500, pay: 350, scope: 2),
        Project(id: 5, title: "Das Buch der Gezeiten", words: 1_000, pay: 750, scope: 3),
        Project(id: 6, title: "Nachtzug nach Norden", words: 2_500, pay: 2_000, scope: 3),
        Project(id: 7, title: "Atlas der Wolken", words: 5_000, pay: 4_250, scope: 4),
        Project(id: 8, title: "Die letzte Insel", words: 10_000, pay: 9_000, scope: 4),
    ]

    public static let places = [
        ShopItem(title: "Dachatelier", place: true, index: 0, price: 0),
        ShopItem(title: "Leuchtturm", place: true, index: 1, price: 120),
        ShopItem(title: "Berghütte", place: true, index: 2, price: 480),
        ShopItem(title: "Sternwarte", place: true, index: 3, price: nil),
    ]

    public static let outfits = [
        ShopItem(title: "Ohne Accessoire", place: false, index: 0, price: 0),
        ShopItem(title: "Waldschal", place: false, index: 1, price: 35),
        ShopItem(title: "Rotes Barett", place: false, index: 2, price: 150),
        ShopItem(title: "Zauberhut", place: false, index: 3, price: nil),
    ]

    // Keys are completed project counts. Only awarding a project can trigger delivery.
    static let surprises: [Int: (letter: Letter, gift: ShopItem)] = [
        2: (Letter(
            id: 2, sender: "Mira, die Eule", title: "Ein Platz unter den Sternen",
            body: """
            Ich habe deine Geschichten bis zum Morgengrauen gelesen. Oben in der Sternwarte habe ich dir einen Schreibtisch ans Fenster gerückt. Der Schlüssel liegt im Umschlag!
            """
        ), places[3]),
        5: (Letter(
            id: 5, sender: "Jori, der Dachs", title: "Hut ab!",
            body: """
            Mein erster Zauberspruch hat nur meine Socken verschwinden lassen. Vielleicht steckt die Magie ja in deinen Worten? Den Zauberhut schenke ich dir.
            """
        ), outfits[3]),
    ]
}
