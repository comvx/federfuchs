import SwiftUI
import FederfuchsKit

enum Snapshot {
    static func run(_ desk: Desk, panel: NSPanel, directory: String) async {
        let only = ProcessInfo.processInfo.environment["APP_SNAPSHOT_PAGES"]?.split(separator: ",").map(String.init)
        try? FileManager.default.createDirectory(atPath: directory, withIntermediateDirectories: true)
        for mode in ["light", "dark"] {
            NSApp.appearance = NSAppearance(named: mode == "light" ? .aqua : .darkAqua)
            for name in ["home", "compact", "writing", "sleep", "projects", "skills", "shop", "outfits", "mail", "letter",
                         "reward", "settings", "timer", "goals", "minimal", "journal"] {
                if let only, !only.contains(name) { continue }
                desk.save = Save()
                desk.sleeping = name == "sleep"
                desk.typing = name == "writing"
                desk.outfits = name == "outfits"
                desk.navigate(name == "outfits" ? .shop : Page.allCases.first { String(describing: $0) == name } ?? .home)
                if name == "compact" { desk.toggleSize() }
                if ["reward", "mail", "letter", "shop", "skills", "outfits"].contains(name) {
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
                try? await Task.sleep(for: .milliseconds(220))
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
