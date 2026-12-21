import SwiftUI
import FederfuchsKit

enum TestScenario: CaseIterable {
    case shop, mission, reward, mail, goal, timer

    var title: String {
        switch self {
        case .shop: "Laden · 5.000"
        case .mission: "Auftrag"
        case .reward: "Belohnung"
        case .mail: "Briefgeschenk"
        case .goal: "Wortziel"
        case .timer: "Pause in 5 s"
        }
    }

    /// Use the same progression and reward paths as a normal game.
    var game: Game {
        var game = Game()
        switch self {
        case .shop:
            game.minimalist = true
            game.ratio = 1
            game.startGoal(title: "Testbudget", words: 5_000)
            for _ in 0..<5_000 { game.typeKey() }
            game.claim()
            game.ratio = 5
            game.minimalist = false
        case .mission, .reward, .mail:
            if self == .mail {
                for _ in 0..<(Game.projects[0].words * game.keysPerWord) { game.typeKey() }
                game.claim()
                game.start(Game.projects[0])
            }
            if let project = game.active {
                let remainingKeys = self == .mission ? 1 : 0
                for _ in 0..<(project.words * game.keysPerWord - remainingKeys) { game.typeKey() }
            }
        case .goal:
            game.minimalist = true
            game.startGoal(title: "Eine Zeile am Meer", words: 10)
            for _ in 0..<(10 * game.keysPerWord - 1) { game.typeKey() }
        case .timer:
            break
        }
        return game
    }
}

struct DebugOptions: View {
    let desk: Desk
    @State private var confirmClose = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Fuchs ausprobieren").font(Ink.heading)
                Spacer()
                Button(desk.fox.outside ? "Ins Atelier" : "Kurz auf den Desktop") {
                    desk.navigate(.home)
                    desk.fox.toggle()
                }
            }
            HStack(spacing: 8) {
                Button("Tippen") { desk.simulateTyping(true) }
                Button("Schlafen") { desk.simulateTyping(false) }
                Button {
                    desk.navigate(.home)
                    desk.reminder.preview()
                } label: {
                    Label("Peitsche am Beispieltab", systemImage: "play.fill")
                        .frame(maxWidth: .infinity)
                }.buttonStyle(SoftButton(primary: true))
            }
            Rule()
            HStack {
                Text("Echte YouTube-Tabs").font(Ink.heading)
                Spacer()
                Button("15 s Countdown") { close(immediately: false) }
                Button("Jetzt …") { confirmClose = true }
                    .accessibilityLabel("Echte YouTube-Tabs jetzt schließen")
            }
            Text("Gilt auch ohne Auftrag. Der Fuchs prüft Tab-Adressen lokal und schließt YouTube in den freigegebenen Browsern.")
                .font(Ink.small).foregroundStyle(Ink.dim).fixedSize(horizontal: false, vertical: true)
            BrowserPermissions(browsers: desk.reminder.browsers)
            Rule()
            VStack(alignment: .leading, spacing: 4) {
                Text("Testspiel").font(Ink.heading)
                Text("Dein Spielstand bleibt erhalten. Oben beendest du den Test.")
                    .font(Ink.small).foregroundStyle(Ink.dim).fixedSize(horizontal: false, vertical: true)
            }
            Grid(horizontalSpacing: 8, verticalSpacing: 8) {
                ForEach(0..<2, id: \.self) { row in
                    GridRow {
                        ForEach(0..<3, id: \.self) { column in
                            let scenario = TestScenario.allCases[row * 3 + column]
                            Button { desk.startTestGame(scenario) } label: {
                                Text(scenario.title).lineLimit(1).frame(maxWidth: .infinity)
                            }
                        }
                    }
                }
            }
        }
        .alert("YouTube-Tabs jetzt schließen?", isPresented: $confirmClose) {
            Button("Abbrechen", role: .cancel) {}
            Button("Tabs schließen", role: .destructive) { close(immediately: true) }
        } message: {
            Text("Der Fuchs schließt alle offenen YouTube-Tabs in freigegebenen Browsern ohne Countdown. Nicht gespeicherte Eingaben auf diesen Seiten können verloren gehen.")
        }
    }

    private func close(immediately: Bool) {
        desk.navigate(.home)
        desk.reminder.testYouTube(immediately: immediately)
    }
}
