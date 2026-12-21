import SwiftUI
import FederfuchsKit

struct Pages: View {
    @Bindable var desk: Desk
    @State private var abandoning = false
    @State private var goalName = ""
    @State private var target = "500"
    private var game: Game { desk.game }

    var body: some View {
        VStack(spacing: 0) {
            Rule()
            HStack {
                Text(desk.page.title).font(Ink.title)
                Spacer()
                if [.skills, .projects].contains(desk.page) {
                    Money(value: game.coins)
                } else if [.debug, .reminders].contains(desk.page) {
                    Button("Zurück") { desk.navigate(.settings) }
                } else if [.timer, .settings].contains(desk.page) {
                    Button("Zum Atelier") { desk.navigate(.home) }
                }
            }
            .padding(.horizontal, 20).frame(height: 56)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    switch desk.page {
                    case .projects: projects
                    case .skills: skills
                    case .mail: mail
                    case .goals: goals
                    case .journal: journal
                    case .settings: Options(desk: desk)
                    case .timer: TimerPage(desk: desk)
                    case .reminders: ReminderOptions(desk: desk)
                    case .debug: DebugOptions(desk: desk)
                    case .home, .shop: EmptyView()
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20).padding(.bottom, 20)
            }
        }
        .alert("Fortschritt verwerfen?", isPresented: $abandoning) {
            Button("Abbrechen", role: .cancel) {}
            Button("Verwerfen", role: .destructive) { desk.game.abandon() }
        } message: {
            Text("Der Fortschritt dieser Aufgabe geht verloren. Deine Statistik und Münzen bleiben erhalten.")
        }
    }

    @ViewBuilder private var active: some View {
        if let p = game.active {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(p.title).lineLimit(1)
                    Text("\(game.words) / \(p.words) Wörter").font(Ink.small)
                }
                Spacer()
                if game.reward == nil {
                    Button("Verwerfen") {
                        if game.words == 0 && game.partialKeys == 0 { desk.game.abandon() }
                        else { abandoning = true }
                    }.buttonStyle(SoftButton(quiet: true))
                }
                Button(game.reward == nil ? "Weiter" : "Abschluss") { desk.navigate(.home) }
                    .buttonStyle(SoftButton(primary: true))
            }
            .padding(12).background(Ink.bar, in: RoundedRectangle(cornerRadius: Ink.radius))
        }
    }

    @ViewBuilder private var projects: some View {
        active
        Text("Umfang \(game.level(.scope)) von 4  ·  \(game.completedProjects) abgeschlossen")
            .font(Ink.small).foregroundStyle(Ink.dim)
        ForEach(Game.projects.filter { $0.id != game.active?.id }) { p in
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(p.title)
                    Text("\(p.words) Wörter").font(Ink.small).foregroundStyle(Ink.dim)
                }
                Spacer()
                Money(value: game.payout(p))
                if p.scope > game.level(.scope) {
                    Label("Stufe \(p.scope)", systemImage: "lock.fill").font(Ink.small)
                        .frame(width: 76).foregroundStyle(Ink.dim)
                } else {
                    Button("Starten") { if desk.game.start(p) { desk.navigate(.home) } }
                        .disabled(!game.canStart(p)).frame(width: 76)
                        .help(game.active == nil ? "Auftrag annehmen" : "Beende zuerst den aktuellen Auftrag.")
                }
            }
            Rule()
        }
    }

    @ViewBuilder private var skills: some View {
        Text("Jede Stufe verbessert alle Aufträge. Bei mindestens 70 % Stimmung gibt es 20 % mehr Grundlohn.")
            .font(Ink.small).foregroundStyle(Ink.dim).fixedSize(horizontal: false, vertical: true)
        ForEach(Skill.allCases, id: \.self) { skill in
            Rule()
            HStack(spacing: 12) {
                Image(systemName: skill == .speed ? "keyboard" : skill == .quality ? "pencil.tip" : "books.vertical.fill")
                    .font(.title2).frame(width: 36, height: 36)
                    .foregroundStyle(Ink.accent).background(Ink.faint, in: RoundedRectangle(cornerRadius: Ink.radius))
                VStack(alignment: .leading, spacing: 4) {
                    Text(skill.title).font(Ink.heading)
                    Text("Stufe \(game.level(skill)) von 4").font(Ink.small).foregroundStyle(Ink.rust)
                }
                Spacer()
                if let cost = game.upgradeCost(skill) {
                    Button {
                        if desk.game.upgrade(skill) { desk.show("\(skill.title) verbessert!") }
                    } label: { HStack { Image(systemName: "arrow.up"); Money(value: cost) } }
                    .disabled(game.coins < cost).help("Verbessern für \(cost) Münzen")
                } else { Text("Maximum").foregroundStyle(Ink.accent) }
            }
            Text(skill.detail).font(Ink.small).foregroundStyle(Ink.dim)
        }
    }

    @ViewBuilder private var mail: some View {
        if game.letters.isEmpty {
            empty("envelope.open", "Noch keine Post", "Manchmal kommt beim Abschluss eines Auftrags ein Brief mit einem Geschenk.")
        }
        ForEach(game.letters) { letter in
            Button {
                if desk.openLetter == letter.id { desk.openLetter = nil }
                else {
                    desk.openLetter = letter.id
                    if desk.game.read(letter) { desk.show("Geschenk im Laden freigeschaltet!") }
                }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: letter.read ? "envelope.open" : "envelope.badge.fill").foregroundStyle(Ink.accent)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(letter.title)
                        Text(letter.sender).font(Ink.small).foregroundStyle(Ink.dim)
                    }
                    Spacer()
                    Image(systemName: desk.openLetter == letter.id ? "chevron.up" : "chevron.down")
                }.padding(.vertical, 8).contentShape(Rectangle())
            }.buttonStyle(SoftButton(quiet: true))
            if desk.openLetter == letter.id {
                Text(letter.body).font(.system(size: 16, design: .serif)).lineSpacing(4).fixedSize(horizontal: false, vertical: true)
                Button("Geschenk ansehen") {
                    desk.openStore(letter.id == 5 ? .outfits : .places)
                    desk.navigate(.shop)
                }
            }
            Rule()
        }
    }

    @ViewBuilder private var goals: some View {
        active
        if game.active == nil {
            TextField("Titel (optional)", text: $goalName)
                .textFieldStyle(.roundedBorder).controlSize(.large)
            HStack {
                Text("Wortziel")
                Spacer()
                TextField("1 – 1.000.000", text: $target)
                    .textFieldStyle(.roundedBorder).frame(width: 128)
                    .multilineTextAlignment(.trailing)
            }
            Button("Ziel starten") {
                if let amount = Int(target), desk.game.startGoal(title: goalName, words: amount) {
                    desk.navigate(.home)
                }
            }
            .buttonStyle(SoftButton(primary: true))
            .disabled(!(1...1_000_000).contains(Int(target) ?? 0))
        }
        Rule()
        Stepper("\(game.ratio) Anschläge pro Wort", value: $desk.game.ratio, in: 1...20)
        Text("Für jedes geschätzte Wort bekommst du sofort eine Münze. Erreichte Ziele landen im Journal.")
            .font(Ink.small).foregroundStyle(Ink.dim).fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private var journal: some View {
        HStack {
            metric("Heute", game.todayWords)
            metric("Wörter gesamt", game.totalWords)
            metric("Ziele erreicht", game.completedGoals)
        }.padding(12).background(Ink.bar, in: RoundedRectangle(cornerRadius: Ink.radius))
        if let goal = game.active, game.reward == nil {
            Text(goal.title).lineLimit(1)
            Gauge(fraction: Double(game.words) / Double(goal.words))
            Text("\(game.words) / \(goal.words) Wörter").font(Ink.small)
        }
        if game.journal.isEmpty {
            empty("book.closed", "Dein erstes Kapitel", "Schließe ein Wortziel ab, um es hier festzuhalten.")
        }
        LazyVStack(spacing: 12) {
            ForEach(game.journal) { entry in
                Rule()
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(entry.title).lineLimit(2)
                        Text(entry.date, format: .dateTime.day().month().year().hour().minute())
                            .foregroundStyle(Ink.dim).font(Ink.small)
                    }
                    Spacer()
                    Text("\(entry.words) Wörter").fixedSize()
                }
            }
        }
    }

    private func metric(_ name: String, _ value: Int) -> some View {
        VStack(spacing: 4) {
            Text(value.formatted()).font(Ink.heading).lineLimit(1).minimumScaleFactor(0.7)
            Text(name).font(Ink.small).foregroundStyle(Ink.dim)
        }.frame(maxWidth: .infinity)
    }

    private func empty(_ symbol: String, _ title: String, _ detail: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: symbol).font(.largeTitle).foregroundStyle(Ink.accent)
            Text(title).font(Ink.heading)
            Text(detail).font(Ink.body).foregroundStyle(Ink.dim)
                .multilineTextAlignment(.center).frame(maxWidth: 300)
        }.frame(maxWidth: .infinity).padding(.vertical, 40)
    }
}
