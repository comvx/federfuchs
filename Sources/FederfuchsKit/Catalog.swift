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

public enum ShopCategory: String, CaseIterable, Identifiable, Sendable {
    case places, outfits, furs, machines

    public var id: Self { self }

    public var title: String {
        switch self {
        case .places: "Orte"
        case .outfits: "Outfits"
        case .furs: "Fellfarben"
        case .machines: "Maschinen"
        }
    }

    public var sections: [String] {
        switch self {
        case .places: ["Drinnen", "Draußen", "Natur", "Reisen", "Fantasie"]
        case .outfits: ["Accessoires", "Neue Hüte"]
        case .furs: ["Fellfarben"]
        case .machines: ["Modelle"]
        }
    }

    public func items(in section: Int) -> ArraySlice<ShopItem> {
        guard sections.indices.contains(section) else { return [] }
        if self == .furs { return items[...] }
        return items.dropFirst(section * 4).prefix(4)
    }

    public var items: [ShopItem] {
        switch self {
        case .places: Game.places
        case .outfits: Game.outfits
        case .furs: Game.furs
        case .machines: Game.machines
        }
    }
}

public struct ShopItem: Identifiable, Equatable, Sendable {
    // These identifiers are already stored in players' inventories.
    public var id: String {
        switch category {
        case .places: "place-\(index)"
        case .outfits: "outfit-\(index)"
        case .furs: "fur-\(index)"
        case .machines: "machine-\(index)"
        }
    }
    public let title: String
    public let category: ShopCategory
    public let index: Int
    public let price: Int?
    let bonusPercent: Int

    init(_ title: String, _ category: ShopCategory, index: Int, price: Int?, bonusPercent: Int = 0) {
        self.title = title
        self.category = category
        self.index = index
        self.price = price
        self.bonusPercent = bonusPercent
    }

    public var place: Bool { category == .places }
    public var detail: String? {
        guard category == .machines else { return nil }
        return bonusPercent == 0 ? "Standardmodell" : "\(bonusPercent) % mehr Grundlohn"
    }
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
        ShopItem("Dachatelier", .places, index: 0, price: 0),
        ShopItem("Leuchtturm", .places, index: 1, price: 120),
        ShopItem("Berghütte", .places, index: 2, price: 480),
        ShopItem("Sternwarte", .places, index: 3, price: nil),
        ShopItem("Palmenstrand", .places, index: 4, price: 30),
        ShopItem("Weltraum", .places, index: 5, price: 300),
        ShopItem("Gipfelwiese", .places, index: 6, price: 85),
        ShopItem("Vulkanstrand", .places, index: 7, price: 220),

        ShopItem("Glühwürmchenwald", .places, index: 8, price: 35),
        ShopItem("Kirschblüten", .places, index: 9, price: 55),
        ShopItem("Polarlicht", .places, index: 10, price: 90),
        ShopItem("Seerosen", .places, index: 11, price: 45),

        ShopItem("Nachtzug", .places, index: 12, price: 95),
        ShopItem("Regencafé", .places, index: 13, price: 30),
        ShopItem("Wüstenoase", .places, index: 14, price: 140),
        ShopItem("Segelschiff", .places, index: 15, price: 195),

        ShopItem("Kristallhöhle", .places, index: 16, price: 125),
        ShopItem("Wolkenschloss", .places, index: 17, price: 270),
        ShopItem("Korallenriff", .places, index: 18, price: 150),
        ShopItem("Pilzdorf", .places, index: 19, price: 35),
    ]

    public static let outfits = [
        ShopItem("Ohne Accessoire", .outfits, index: 0, price: 0),
        ShopItem("Waldschal", .outfits, index: 1, price: 35),
        ShopItem("Rotes Barett", .outfits, index: 2, price: 150),
        ShopItem("Zauberhut", .outfits, index: 3, price: nil),
        ShopItem("Königskrone", .outfits, index: 4, price: 240),
        ShopItem("Sonnenhut", .outfits, index: 5, price: 25),
        ShopItem("Piratenhut", .outfits, index: 6, price: 95),
        ShopItem("Zylinder", .outfits, index: 7, price: 175),
    ]

    public static let furs = [
        ShopItem("Fuchsrot", .furs, index: 0, price: 0),
        ShopItem("Polarweiß", .furs, index: 1, price: 30),
        ShopItem("Silbergrau", .furs, index: 2, price: 55),
        ShopItem("Schokobraun", .furs, index: 3, price: 40),
        ShopItem("Rosé", .furs, index: 4, price: 70),
        ShopItem("Eisblau", .furs, index: 5, price: 110),
    ]

    public static let machines = [
        ShopItem("Waldgrün", .machines, index: 0, price: 0),
        ShopItem("Kirschrot", .machines, index: 1, price: 35, bonusPercent: 10),
        ShopItem("Mitternacht", .machines, index: 2, price: 160, bonusPercent: 20),
        ShopItem("Goldfeder", .machines, index: 3, price: 420, bonusPercent: 35),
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
