import Foundation
import Testing
@testable import FederfuchsKit

private let catalog = Game.places + Game.outfits
private let paidItems = catalog.filter { ($0.price ?? 0) > 0 }
private let testDate = Date(timeIntervalSince1970: 1_735_732_800)

private extension Game {
    mutating func enterKeys(_ count: Int) {
        for _ in 0..<count { typeKey(at: testDate) }
    }

    // Continue playing with the decoded value to exercise the actual relaunch path.
    mutating func reload() throws {
        let saved = try JSONEncoder().encode(self)
        let decoded = try JSONDecoder().decode(Game.self, from: saved)
        try #require(decoded == self)
        self = decoded
    }
}

@Test func shopIdentifiersAreUniqueAcrossTabs() {
    #expect(Set(catalog.map(\.id)).count == catalog.count)
    #expect(Game.places.allSatisfy { $0.place })
    #expect(Game.outfits.allSatisfy { !$0.place })
    #expect(catalog.filter { $0.price == nil }.count == 2)
}

@Test(arguments: paidItems, [false, true])
func shopAtExactBalance(item: ShopItem, minimalist: Bool) throws {
    let price = try #require(item.price)
    var game = Game()
    game.minimalist = true
    game.ratio = 1
    try #require(game.startGoal(title: "Einkauf", words: price) == true)
    game.enterKeys(price - 1)
    game.minimalist = minimalist
    let before = game
    #expect(game.select(item) == false)
    #expect(game == before)
    game.minimalist = true
    game.enterKeys(1)
    game.minimalist = minimalist
    try game.reload()
    #expect(game.select(item) == true)
    #expect(game.coins == 0)
    try game.reload()
    game.minimalist.toggle()
    #expect(game.owns(item))
    #expect(game.equipped(item))
    #expect(game.select(item) == false)
    game.minimalist = true
    #expect(game.reward?.pay == price)
    #expect(game.claim() == true)
    #expect(game.coins == 0)
    try game.reload()
}

@Test func allLocationAndOutfitPairsAfterDelayedGiftOpening() throws {
    var game = Game()
    let budget = paidItems.compactMap(\.price).reduce(0, +)
    game.minimalist = true
    game.ratio = 1
    try #require(game.startGoal(title: "Inventar", words: budget) == true)
    game.enterKeys(budget)
    try #require(game.claim() == true)
    for item in paidItems {
        try #require(game.select(item) == true)
        try game.reload()
    }
    #expect(game.coins == 0)
    game.minimalist = false
    for index in 1...5 {
        if index > 1 { try #require(game.start(Game.projects[0]) == true) }
        let project = try #require(game.active)
        game.enterKeys(project.words * game.keysPerWord)
        try #require(game.claim() == true)
        try game.reload()
    }
    #expect(game.letters.map(\.id) == [5, 2])
    for item in catalog where item.price == nil {
        #expect(!game.owns(item))
        #expect(game.select(item) == false)
    }

    let balance = game.coins
    for letter in game.letters {
        try #require(game.read(letter) == true)
        try game.reload()
        #expect(game.read(letter) == false)
    }
    #expect(catalog.allSatisfy { game.owns($0) })
    for place in Game.places {
        for outfit in Game.outfits {
            for minimalist in [false, true] {
                game.minimalist = minimalist
                game.select(place)
                game.select(outfit)
                try game.reload()
                #expect(Game.places.filter(game.equipped) == [place])
                #expect(Game.outfits.filter(game.equipped) == [outfit])
                #expect(game.coins == balance)
            }
        }
    }
}

@Test func everyUpgradeAndEveryProjectSurvivesRelaunch() throws {
    var game = Game()
    game.minimalist = true
    game.ratio = 1
    let budget = 3 * (35 + 180 + 850)
    try #require(game.startGoal(title: "Talente", words: budget) == true)
    game.enterKeys(budget)
    try #require(game.claim() == true)
    game.minimalist = false
    for skill in Skill.allCases {
        for level in 2...4 {
            try #require(game.upgrade(skill) == true)
            try game.reload()
            #expect(game.level(skill) == level)
        }
        #expect(game.upgrade(skill) == false)
        #expect(game.upgradeCost(skill) == nil)
    }
    #expect(game.coins == 0)
    #expect(game.keysPerWord == 2)
    try #require(game.abandon() == true)
    var earnings = 0
    for project in Game.projects {
        try #require(game.start(project) == true)
        game.enterKeys(project.words * game.keysPerWord - 1)
        try game.reload()
        #expect(game.words == project.words - 1)
        #expect(game.partialKeys == 1)
        #expect(game.reward == nil)
        game.enterKeys(1)
        let reward = try #require(game.reward)
        #expect(reward.words == project.words)
        #expect(reward.pay == game.payout(project))
        try game.reload()
        #expect(game.reward == reward)
        try #require(game.claim() == true)
        earnings += reward.pay
        try game.reload()
        #expect(game.claim() == false)
        #expect(game.coins == earnings)
    }
    #expect(game.completedProjects == Game.projects.count)
    #expect(game.totalWords == Game.projects.map(\.words).reduce(0, +))
    #expect(game.mood == 0)
}

@Test func switchingOnEveryKeystrokeKeepsBothWordCounters() throws {
    var game = Game()
    game.minimalist = true
    game.ratio = 3
    try #require(game.startGoal(title: "Wechsel", words: 80) == true)
    for count in 1...240 {
        for minimalist in [false, true] {
            game.minimalist = minimalist
            game.enterKeys(1)
            let ratio = minimalist ? 3 : 5
            #expect(game.words == count / ratio)
            #expect(game.partialKeys == count % ratio)
            if count.isMultiple(of: 7) { try game.reload() }
        }
    }
    #expect(game.reward?.pay == 80)
    game.minimalist = false
    #expect(game.words == 48)
    #expect(game.reward == nil)
    #expect(game.coins == 80)
}
