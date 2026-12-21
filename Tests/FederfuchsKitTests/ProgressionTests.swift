import Foundation
import Testing
@testable import FederfuchsKit

private let catalog = ShopCategory.allCases.flatMap(\.items)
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
    #expect(ShopCategory.allCases.map { $0.items.count } == [20, 8, 6, 4])
    #expect(catalog.filter { $0.price == nil }.count == 2)
    for category in ShopCategory.allCases {
        let items = category.items
        #expect(category.sections.indices.flatMap { category.items(in: $0) } == items)
        let capacity = category == .furs ? 6 : 4
        #expect(category.sections.indices.allSatisfy { (1...capacity).contains(category.items(in: $0).count) })
        #expect(category.items(in: -1).isEmpty && category.items(in: Int.max).isEmpty)
        #expect(items.map(\.index) == Array(items.indices))
        #expect(items.allSatisfy { $0.category == category })
        #expect(items.allSatisfy { ($0.detail != nil) == (category == .machines) })
        #expect(items.filter(Game().equipped) == items.filter { $0.price == 0 })
        // A first project with the mood bonus earns 36 coins.
        let firstNewIndex = category == .places || category == .outfits ? 4 : 1
        #expect(items.dropFirst(firstNewIndex).contains { (1...36).contains($0.price ?? 0) })
    }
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

@Test func allShopCombinationsAfterDelayedGiftOpening() throws {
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
    let combinations = ShopCategory.allCases.reduce([[]] as [[ShopItem]]) { sets, category in
        sets.flatMap { set in category.items.map { set + [$0] } }
    }
    for selection in combinations {
        for minimalist in [false, true] {
            game.minimalist = minimalist
            for item in selection { game.select(item) }
            try game.reload()
            #expect(catalog.filter(game.equipped) == selection)
            #expect(game.coins == balance)
        }
    }
}

@Test func oldShopSaveKeepsProgressPurchasesAndGift() throws {
    // Original two-category JSON layout, including the preexisting inventory IDs.
    let json = """
    {
      "campaign":{"active":{"id":2,"pay":75,"scope":1,"title":"Waldgeflüster","words":120},
                  "completed":2,"daily":102,"day":699922800,"partialKeys":3,"total":102,"words":2},
      "free":{"completed":1,"daily":200,"day":699922800,"partialKeys":0,"total":200,"words":0},
      "inbox":[{"body":"Der Schlüssel liegt im Umschlag!","id":2,"read":true,
                "sender":"Mira, die Eule","title":"Ein Platz unter den Sternen"}],
      "inventory":["outfit-1","place-0","outfit-0","place-1","place-3"],
      "journal":[{"date":700000000,"id":1,"pay":200,"title":"Prolog","words":200}],
      "levels":["quality",2],"goalRatio":1,"minimalist":false,"mood":80,"outfit":1,"place":3,"coins":96
    }
    """
    var game = try JSONDecoder().decode(Game.self, from: Data(json.utf8))
    #expect(game.fur == 0 && game.machine == 0)
    #expect(game.owns(Game.furs[0]) && game.owns(Game.machines[0]))
    #expect(game.owns(Game.places[1]))
    #expect(game.payout(Game.projects[1]) == 108)
    #expect(game.select(Game.furs[1]) == true)
    #expect(game.select(Game.machines[1]) == true)
    try game.reload()
    #expect(game.coins == 31)
    #expect(game.outfit == 1 && game.place == 3)
    #expect(game.fur == 1 && game.machine == 1)
    #expect(game.equipped(Game.outfits[1]) && game.owns(Game.places[3]))
    #expect(game.letters.first?.read == true)
    #expect(game.active == Game.projects[1])
    #expect(game.words == 2 && game.partialKeys == 3)
    #expect(game.journal.first?.title == "Prolog")
    #expect(game.level(.quality) == 2 && game.ratio == 1)
    #expect(game.select(Game.machines[0]) == true)
    #expect(game.select(Game.furs[0]) == true)
    #expect(game.coins == 31)
}

@Test(arguments: Game.machines)
func machineBonusAppliesOnlyToCampaignBasePay(_ machine: ShopItem) throws {
    let percent = [0, 10, 20, 35][machine.index]
    let cost = try #require(machine.price)
    let detail = percent == 0 ? "Standardmodell" : "\(percent) % mehr Grundlohn"
    #expect(machine.detail == detail)
    var game = Game()
    game.minimalist = true
    game.ratio = 1
    try #require(game.startGoal(title: "Einkauf", words: cost + 35) == true)
    game.enterKeys(cost)
    if cost > 0 { try #require(game.select(machine) == true) }
    game.enterKeys(35)
    #expect(game.reward?.pay == cost + 35)
    #expect(game.coins == 35)
    try #require(game.claim() == true)
    game.minimalist = false
    try #require(game.upgrade(.quality) == true)
    let project = try #require(game.active)
    let pay = project.pay * (100 + 25 + 20 + percent) / 100
    #expect(game.payout(project) == pay)
    game.enterKeys(project.words * game.keysPerWord)
    game.select(Game.machines[0])
    try game.reload()
    #expect(game.reward?.pay == pay)
    try #require(game.claim() == true)
    #expect(game.coins == pay)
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
