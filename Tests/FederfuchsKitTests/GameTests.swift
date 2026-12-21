import Foundation
import Testing
@testable import FederfuchsKit

private extension Game {
    mutating func type(_ count: Int) {
        for _ in 0..<count { typeKey() }
    }

    mutating func finish() {
        guard let active else { return }
        type((active.words - words) * keysPerWord - partialKeys)
    }

    mutating func fund(_ amount: Int) {
        minimalist = true
        ratio = 1
        startGoal(title: "", words: amount)
        finish()
        claim()
        minimalist = false
    }

    func restored() throws -> Game {
        try JSONDecoder().decode(Game.self, from: JSONEncoder().encode(self))
    }
}

@Test func campaignStopsAtRewardUntilClaimed() throws {
    var game = Game()
    let first = Game.projects[0]
    #expect(game.active == first)
    #expect(game.start(first) == false)
    #expect(game.claim() == false)
    #expect(game.startGoal(title: "Test", words: 10) == false)
    game.type(first.words * 5 - 1)
    #expect(game.partialKeys == 4)
    #expect(game.words == first.words - 1)
    #expect(game.reward == nil)
    #expect(game.typeKey() == true)
    #expect(game.reward?.pay == 36)
    #expect(game.completedProjects == 1)
    #expect(game.coins == 0)
    #expect(game.typeKey() == false)
    #expect(game.abandon() == false)
    #expect(game.start(first) == false)
    let pending = try game.restored()
    #expect(pending == game)
    #expect(game.claim() == true)
    #expect(game.claim() == false)
    #expect(game.coins == 36)
    #expect(game.active == nil)
    #expect(game.typeKey() == false)
    #expect(game.totalWords == 50)
    #expect(game.start(first) == true)
    #expect(game.words == 0)
}

@Test func projectsHaveScopeRequirements() {
    var game = Game()
    #expect(game.upgrade(.scope) == false)
    #expect(game.abandon() == true)
    game.fund(1_065)
    for scope in 1...4 {
        for project in Game.projects {
            #expect(game.canStart(project) == (project.scope <= scope))
            #expect(game.start(project) == (project.scope <= scope))
            game.abandon()
        }
        #expect(game.level(.scope) == scope)
        #expect(game.upgrade(.scope) == (scope < 4))
    }
    #expect(game.upgradeCost(.scope) == nil)
    #expect(game.coins == 0)
}

@Test func modeSwitchKeepsSeparateProgressEvenDuringReward() throws {
    var game = Game()
    game.type(7)
    game.minimalist = true
    #expect(game.active == nil)
    #expect(game.start(Game.projects[0]) == false)
    #expect(game.care() == false)
    #expect(game.startGoal(title: "   Ein  langer\n  Tag   ", words: 2) == true)
    #expect(game.active?.title == "Ein langer Tag")
    #expect(game.startGoal(title: "Ersatz", words: 3) == false)
    game.ratio = 3
    game.type(4)
    #expect(game.coins == 1)
    #expect(game.words == 1)
    #expect(game.partialKeys == 1)
    game.minimalist = false
    #expect(game.words == 1)
    #expect(game.partialKeys == 2)
    game.finish()
    game.minimalist = true
    #expect(game.reward == nil)
    game.finish()
    #expect(game.reward?.pay == 2)
    #expect(game.journal.map(\.title) == ["Ein langer Tag"])
    #expect(game.coins == 2)
    let restored = try game.restored()
    #expect(restored == game)
    #expect(game.claim() == true)
    #expect(game.coins == 2)
    #expect(game.totalWords == 2)
    game.minimalist = false
    #expect(game.reward?.pay == 36)
    #expect(game.claim() == true)
    #expect(game.coins == 38)
    #expect(game.totalWords == 50)
}

@Test func partialProgressScalesWithRatioAndSpeed() {
    var game = Game()
    game.fund(35)
    game.type(4)
    #expect(game.upgrade(.speed) == true)
    #expect(game.keysPerWord == 4)
    #expect(game.partialKeys == 3)
    game.typeKey()
    #expect(game.words == 1)
    game.minimalist = true
    game.startGoal(title: "", words: 150)
    game.ratio = 100
    #expect(game.ratio == 20)
    game.type(18)
    game.ratio = 5
    #expect(game.partialKeys == 4)
    game.typeKey()
    #expect(game.words == 1)
    game.ratio = -4
    #expect(game.keysPerWord == 1)
    game.typeKey()
    #expect(game.words == 2)
    game.minimalist = false
    #expect(game.keysPerWord == 4)
}

@Test func secretMailOnlyOnCompletion() throws {
    var game = Game()
    for count in 1...6 {
        let expected = [2, 5].contains(count)
        let oldLetters = game.letters
        if count > 1 { #expect(game.start(Game.projects[0]) == true) }
        game.type(249)
        #expect(game.reward == nil)
        #expect(game.letters == oldLetters)
        game.typeKey()
        #expect((game.reward?.letter != nil) == expected)
        if expected {
            let letter = try #require(game.reward?.letter)
            let gift = count == 2 ? Game.places[3] : Game.outfits[3]
            #expect(!game.owns(gift))
            #expect(game.select(gift) == false)
            game.minimalist = true
            #expect(game.letters.isEmpty)
            #expect(game.read(letter) == false)
            game.minimalist = false
            #expect(game.read(letter) == true)
            #expect(game.read(letter) == false)
            #expect(game.reward?.letter?.read == true)
            #expect(game.owns(gift))
            #expect(game.select(gift) == true)
            #expect(game.equipped(gift))
        }
        #expect(game.claim() == true)
    }
    #expect(game.letters.map(\.id) == [5, 2])
}

@Test func goalsHaveBoundsAndDoNotSpawnLetters() {
    var game = Game()
    game.minimalist = true
    #expect(game.startGoal(title: "", words: 0) == false)
    #expect(game.startGoal(title: "", words: 1_000_001) == false)
    #expect(game.startGoal(title: " ", words: 1_000_000) == true)
    #expect(game.active?.title == "Freies Schreiben")
    game.type(6)
    #expect(game.abandon() == true)
    #expect(game.totalWords == 1)
    #expect(game.words == 0)
    #expect(game.partialKeys == 0)
    #expect(game.journal.isEmpty)
    for n in 1...5 {
        #expect(game.startGoal(title: String(n), words: n) == true)
        game.finish()
        #expect(game.reward?.letter == nil)
        #expect(game.claim() == true)
    }
    #expect(game.journal.map(\.words) == [5, 4, 3, 2, 1])
    #expect(game.coins == 16)
    #expect(game.completedGoals == 5)
    game.minimalist = false
    #expect(game.letters.isEmpty)
    #expect(game.completedProjects == 0)
}

@Test func dailyCountsRollOver() {
    var game = Game()
    let past = Date(timeIntervalSince1970: 1_000)
    for _ in 0..<5 { game.typeKey(at: past) }
    #expect(game.todayWords == 0)
    #expect(game.totalWords == 1)
    game.type(5)
    #expect(game.todayWords == 1)
    #expect(game.totalWords == 2)
}

@Test func moodQualityAndSettlement() {
    var game = Game()
    game.fund(1_000)
    #expect(game.upgrade(.scope) == true)
    game.abandon()
    let project = Game.projects[2]
    #expect(game.start(project) == true)
    #expect(game.payout(project) == 198)
    game.finish()
    #expect(game.mood == 65)
    #expect(game.reward?.pay == 165)
    #expect(game.care() == true)
    #expect(game.payout(project) == 198)
    #expect(game.upgrade(.quality) == true)
    #expect(game.payout(project) == 239)
    #expect(game.reward?.pay == 165)
    #expect(game.care() == true)
    #expect(game.mood == 100)
    #expect(game.care() == false)
    game.minimalist = true
    #expect(game.upgrade(.quality) == false)
}

@Test func shopNeverChargesTwice() throws {
    var game = Game()
    #expect(game.select(Game.outfits[1]) == false)
    #expect(game.owns(Game.places[0]))
    game.fund(155)
    #expect(game.select(Game.outfits[1]) == true)
    #expect(game.select(Game.places[1]) == true)
    #expect(game.coins == 0)
    #expect(game.outfit == 1)
    #expect(game.place == 1)
    #expect(game.select(Game.places[0]) == true)
    #expect(game.select(Game.places[1]) == true)
    #expect(game.select(Game.places[1]) == false)
    #expect(game.coins == 0)
    let restored = try game.restored()
    #expect(restored == game)
}
