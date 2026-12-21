import SwiftUI
import FederfuchsKit

enum Snapshot {
    static func run(_ desk: Desk, panel: NSPanel, directory: String) async {
        let only = ProcessInfo.processInfo.environment["APP_SNAPSHOT_PAGES"]?.split(separator: ",").map(String.init)
        try? FileManager.default.createDirectory(atPath: directory, withIntermediateDirectories: true)
        for mode in ["light", "dark"] {
            NSApp.appearance = NSAppearance(named: mode == "light" ? .aqua : .darkAqua)
            for name in ["home", "compact", "writing", "sleep", "projects", "skills", "shop", "outfits", "outdoors", "hats", "furs", "colors", "machines", "mail", "letter",
                         "reward", "settings", "timer", "goals", "minimal", "journal", "reminders", "whip", "mini-whip", "choose", "empty-mail", "empty-journal", "permission", "debug", "testgame",
                         "beach", "space", "summit", "volcano", "nature", "travel", "fantasy", "preview", "preview-gift", "preview-equipped", "preview-machine"] + (8..<Game.places.count).map({ "place-\($0)" }) {
                if let only, !only.contains(name) { continue }
                if desk.testingGame { desk.endTestGame() }
                desk.reminder.reset()
                desk.save = Save()
                desk.sleeping = name == "sleep"
                desk.typing = name == "writing"
                let stores: [String: ShopCategory] = [
                    "shop": .places, "outdoors": .places, "nature": .places, "travel": .places, "fantasy": .places,
                    "outfits": .outfits, "hats": .outfits,
                    "furs": .furs, "colors": .furs, "machines": .machines
                ]
                if let category = stores[name] {
                    let pages = ["outdoors": 1, "nature": 2, "travel": 3, "fantasy": 4, "hats": 1]
                    desk.openStore(category, shelf: pages[name] ?? 0)
                    if name == "colors" { desk.tryFur(5) }
                    desk.navigate(.shop)
                } else {
                    desk.navigate(Page.allCases.first { String(describing: $0) == name } ?? .home)
                }
                if name.hasPrefix("place-"), let index = Int(name.dropFirst(6)) {
                    desk.game = TestScenario.shop.game
                    desk.game.select(Game.places[index])
                }
                if name.hasPrefix("preview") {
                    desk.navigate(.shop)
                    let item: ShopItem = switch name {
                    case "preview-gift": Game.places[3]
                    case "preview-equipped": Game.places[0]
                    case "preview-machine": Game.machines[3]
                    default: Game.places[10]
                    }
                    desk.preview(item)
                }
                if name == "compact" || name == "mini-whip" { desk.toggleSize() }
                switch name {
                case "whip", "mini-whip":
                    let now = Date()
                    desk.reminder.wrote(at: now.addingTimeInterval(-300))
                    desk.reminder.tick(at: now, settings: desk.reminderSettings, eligible: true)
                case "testgame":
                    desk.startTestGame(.shop)
                case "beach", "space", "summit", "volcano":
                    if let index = ["beach", "space", "summit", "volcano"].firstIndex(of: name) {
                        desk.game = TestScenario.shop.game
                        desk.game.select(Game.places[4 + index])
                        desk.game.select(Game.outfits[[5, 7, 6, 4][index]])
                        desk.game.select(Game.furs[[0, 5, 3, 1][index]])
                        desk.game.select(Game.machines[[1, 2, 0, 3][index]])
                    }
                case "empty-mail": desk.navigate(.mail)
                case "empty-journal": desk.game.minimalist = true; desk.navigate(.journal)
                case "choose": desk.game.abandon(); desk.navigate(.projects)
                case "permission": desk.save.global = true; desk.navigate(.settings)
                default: break
                }
                if stores[name] != nil || ["reward", "mail", "letter", "skills"].contains(name) {
                    desk.game.abandon()
                    for _ in 0..<2 {
                        desk.game.start(Game.projects[1])
                        for _ in 0..<600 { desk.game.typeKey() }
                        desk.game.claim()
                    }
                    if name == "reward" {
                        // Run to a fresh second reward with the accompanying letter.
                        desk.game = Game()
                        for _ in 0..<250 { desk.game.typeKey() }
                        desk.game.claim()
                        desk.game.start(Game.projects[0])
                        for _ in 0..<250 { desk.game.typeKey() }
                    }
                    if name == "letter", let letter = desk.game.letters.first {
                        desk.navigate(.mail)
                        desk.openLetter = letter.id
                        desk.game.read(letter)
                    }
                } else if ["goals", "journal", "minimal"].contains(name) {
                    desk.game.minimalist = true
                    if name != "goals" {
                        desk.game.startGoal(title: "Prolog", words: 100)
                        for _ in 0..<500 { desk.game.typeKey() }
                        desk.game.claim()
                        desk.game.startGoal(title: "Die Rückkehr", words: 400)
                        for _ in 0..<720 { desk.game.typeKey() }
                    }
                } else if name != "home" {
                    for _ in 0..<116 { desk.game.typeKey() }
                }
                try? await Task.sleep(for: .milliseconds(name.hasSuffix("whip") ? 640 : 220))
                let path = directory + "/" + name + "-" + mode
                guard let view = panel.contentView?.superview,
                      let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { exit(1) }
                view.cacheDisplay(in: view.bounds, to: rep)
                do {
                    guard let data = rep.representation(using: .png, properties: [:]) else { exit(1) }
                    try data.write(to: URL(fileURLWithPath: path + ".png"))
                    GridProbes.shared.write(to: path + "-layout.json", window: panel.frame.size)
                } catch { print(error); exit(1) }
            }
        }
        print("SNAPSHOT done \(directory)")
        NSApp.terminate(nil)
    }
}
