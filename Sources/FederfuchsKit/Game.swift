import Foundation

public struct Reward: Equatable, Sendable {
    public let title: String
    public let words: Int
    public let pay: Int
    public let letter: Letter?
}

public struct Entry: Identifiable, Codable, Equatable, Sendable {
    public let id: Int
    public let title: String
    public let words: Int
    public let pay: Int
    public let date: Date
}

/// Each mode keeps its own work in progress, settlement and totals. Only the
/// wallet and wardrobe are shared. No input characters enter this API.
public struct Game: Codable, Equatable, Sendable {
    private struct Progress: Codable, Equatable, Sendable {
        var active: Project?
        var partialKeys = 0
        var words = 0
        var earned: Int?
        var completed = 0
        var total = 0
        var daily = 0
        var day: Date?

        mutating func reset(to project: Project?) {
            active = project
            partialKeys = 0
            words = 0
            earned = nil
        }

        mutating func recordWord(at date: Date) {
            let today = Calendar.current.startOfDay(for: date)
            if day != today {
                daily = 0
                day = today
            }
            daily += 1
            total += 1
            words += 1
        }
    }

    private var campaign = Progress(active: Game.projects[0])
    private var free = Progress()
    private var progress: Progress {
        get { minimalist ? free : campaign }
        set {
            if minimalist { free = newValue } else { campaign = newValue }
        }
    }

    private var levels: [Skill: Int] = [:]
    private var inventory: Set<String> = [Game.places[0].id, Game.outfits[0].id]
    private var inbox: [Letter] = []
    private var goalRatio = 5

    public var minimalist = false
    public private(set) var coins = 0
    public private(set) var mood = 90
    public private(set) var place = 0
    public private(set) var outfit = 0
    public private(set) var journal: [Entry] = []

    // Saves from the original two-tab shop omit these selections. Free items
    // are available even when their IDs were never written to the inventory.
    private var selectedFur: Int?
    private var selectedMachine: Int?
    public var fur: Int { selection(selectedFur, in: Self.furs) }
    public var machine: Int { selection(selectedMachine, in: Self.machines) }

    public init() {}

    public var ratio: Int {
        get { max(1, min(20, goalRatio)) }
        set {
            let value = max(1, min(20, newValue))
            free.partialKeys = free.partialKeys * value / ratio
            goalRatio = value
        }
    }

    public var keysPerWord: Int { minimalist ? ratio : 6 - level(.speed) }
    public var active: Project? { progress.active }
    public var words: Int { progress.words }
    public var partialKeys: Int { progress.partialKeys }
    public var totalWords: Int { progress.total }
    public var todayWords: Int {
        guard let day = progress.day, Calendar.current.isDateInToday(day) else { return 0 }
        return progress.daily
    }
    public var completedGoals: Int { free.completed }
    public var completedProjects: Int { campaign.completed }
    public var letters: [Letter] { minimalist ? [] : inbox }

    public var reward: Reward? {
        guard let pay = progress.earned, let active else { return nil }
        return Reward(title: active.title, words: words, pay: pay,
                      letter: letters.first { $0.id == completedProjects })
    }

    public func canStart(_ project: Project) -> Bool {
        !minimalist && active == nil && project.scope <= level(.scope) && Self.projects.contains(project)
    }

    @discardableResult
    public mutating func start(_ project: Project) -> Bool {
        guard canStart(project) else { return false }
        campaign.reset(to: project)
        return true
    }

    @discardableResult
    public mutating func startGoal(title: String, words: Int) -> Bool {
        guard minimalist, active == nil, (1...1_000_000).contains(words) else { return false }
        let clean = title.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        free.reset(to: Project(
            id: -(completedGoals + 1),
            title: clean.isEmpty ? "Freies Schreiben" : String(clean.prefix(80)),
            words: words, pay: words, scope: 0
        ))
        return true
    }

    @discardableResult
    public mutating func abandon() -> Bool {
        guard active != nil, progress.earned == nil else { return false }
        progress.reset(to: nil)
        return true
    }

    public func payout(_ project: Project) -> Int {
        if project.scope == 0 { return project.words }
        let percent = 100 + 25 * (level(.quality) - 1) + (mood >= 70 ? 20 : 0)
            + Self.machines[machine].bonusPercent
        return project.pay * percent / 100
    }

    @discardableResult
    public mutating func care() -> Bool {
        guard !minimalist, mood < 100 else { return false }
        mood = min(100, mood + 20)
        return true
    }

    @discardableResult
    public mutating func typeKey() -> Bool {
        typeKey(at: .now)
    }

    /// Progress stops exactly at the target until the current reward is accepted.
    /// Save the actual payout so later upgrades or a change in mood cannot alter it.
    @discardableResult
    mutating func typeKey(at date: Date) -> Bool {
        guard let active, progress.earned == nil else { return false }
        progress.partialKeys += 1
        guard partialKeys >= keysPerWord else { return true }
        progress.partialKeys = 0
        progress.recordWord(at: date)
        if minimalist {
            coins += 1
        } else if totalWords.isMultiple(of: 10) {
            mood = max(0, mood - 1)
        }

        if words == active.words {
            let pay = payout(active)
            progress.earned = pay
            progress.completed += 1
            if minimalist {
                journal.insert(Entry(id: completedGoals, title: active.title, words: words,
                                     pay: pay, date: date), at: 0)
            } else if let surprise = Self.surprises[completedProjects] {
                inbox.insert(surprise.letter, at: 0)
            }
        }
        return true
    }

    @discardableResult
    public mutating func claim() -> Bool {
        guard let pay = progress.earned else { return false }
        if !minimalist { coins += pay }
        progress.reset(to: nil)
        return true
    }

    @discardableResult
    public mutating func read(_ letter: Letter) -> Bool {
        guard !minimalist, let index = inbox.firstIndex(where: { $0.id == letter.id }),
              !inbox[index].read, let surprise = Self.surprises[letter.id] else { return false }
        inbox[index].read = true
        inventory.insert(surprise.gift.id)
        return true
    }

    public func level(_ skill: Skill) -> Int {
        levels[skill] ?? 1
    }

    public func upgradeCost(_ skill: Skill) -> Int? {
        switch level(skill) {
        case 1: 35
        case 2: 180
        case 3: 850
        default: nil
        }
    }

    @discardableResult
    public mutating func upgrade(_ skill: Skill) -> Bool {
        guard !minimalist, let cost = upgradeCost(skill), coins >= cost else { return false }
        let oldRatio = keysPerWord
        levels[skill] = level(skill) + 1
        campaign.partialKeys = campaign.partialKeys * keysPerWord / oldRatio
        coins -= cost
        return true
    }

    private func selection(_ index: Int?, in items: [ShopItem]) -> Int {
        guard let index, items.indices.contains(index), owns(items[index]) else { return 0 }
        return index
    }

    public func owns(_ item: ShopItem) -> Bool {
        item.price == 0 || inventory.contains(item.id)
    }

    public func equipped(_ item: ShopItem) -> Bool {
        switch item.category {
        case .places: place == item.index
        case .outfits: outfit == item.index
        case .furs: fur == item.index
        case .machines: machine == item.index
        }
    }

    @discardableResult
    public mutating func select(_ item: ShopItem) -> Bool {
        guard !equipped(item), item.category.items.contains(item) else { return false }
        if !owns(item) {
            guard let cost = item.price, coins >= cost else { return false }
            coins -= cost
            inventory.insert(item.id)
        }
        switch item.category {
        case .places: place = item.index
        case .outfits: outfit = item.index
        case .furs: selectedFur = item.index
        case .machines: selectedMachine = item.index
        }
        return true
    }
}
