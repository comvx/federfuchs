import SwiftUI
import FederfuchsKit

struct ContentView: View {
    @Bindable var desk: Desk
    var body: some View {
        let size = desk.compact ? Ink.miniSize : Ink.panelSize
        VStack(spacing: 0) {
            header.gridProbe("Kopf", area: "Panel")
            Group {
                if desk.compact {
                    MiniAtelier(desk: desk)
                } else if desk.page == .shop {
                    Shop(desk: desk)
                } else if desk.page == .home {
                    Atelier(desk: desk)
                } else {
                    Pages(desk: desk).id(desk.page)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .gridProbe("Inhalt", area: "Panel")
            .overlay(alignment: .bottom) {
                if let notice = desk.storageError ?? desk.notice {
                    Text(notice).font(Ink.small)
                        .padding(.horizontal, 16).padding(.vertical, 8)
                        .foregroundStyle(Ink.paper).background(Ink.text, in: Capsule())
                        .padding(.bottom, 8).allowsHitTesting(false)
                }
            }
            if !desk.compact { navigation.gridProbe("Navigation", area: "Panel") }
        }
        .frame(width: size.width, height: size.height)
        .font(Ink.body).foregroundStyle(Ink.text)
        .background(Ink.paper)
        .tint(Ink.green)
        .buttonStyle(SoftButton())
        .environment(\.locale, Locale(identifier: "de_DE"))
        .gridArea("Panel", inset: 0)
        .overlay { if GridOverlay.enabled { GridOverlay() } }
        .ignoresSafeArea()
    }

    private var header: some View {
        ZStack {
            if desk.testingGame {
                Button { desk.endTestGame() } label: {
                    Label("Test beenden", systemImage: "xmark.circle.fill")
                        .font(Ink.small.bold()).foregroundStyle(Ink.rust)
                }.help("Zum eigenen Spielstand zurückkehren")
            } else {
                Text("Federfuchs").font(.system(size: 18, weight: .bold, design: .serif))
            }
            HStack(spacing: 4) {
                Spacer()
                if !desk.compact {
                    foxButton
                    sizeButton
                }
                Button {
                    desk.setPinned(!desk.save.pinned)
                } label: {
                    Image(systemName: desk.save.pinned ? "pin.fill" : "pin")
                        .foregroundStyle(desk.save.pinned ? Ink.green : Ink.dim)
                        .rotationEffect(.degrees(30)).frame(width: 20)
                }.help("Immer im Vordergrund").accessibilityLabel("Immer im Vordergrund")
                    .accessibilityValue(desk.save.pinned ? "Ein" : "Aus")
                if desk.compact {
                    sizeButton
                } else {
                    Button {
                        desk.navigate(desk.page == .settings ? .home : .settings)
                    } label: {
                        Image(systemName: desk.page == .settings ? "xmark" : "gearshape").frame(width: 20)
                    }.help("Einstellungen (⌘,)").accessibilityLabel("Einstellungen")
                }
            }
            .padding(.trailing, 12)
        }
        .buttonStyle(SoftButton(quiet: true))
        .frame(height: 40)
    }

    private var foxButton: some View {
        let title = desk.fox.outside ? "Zurück ins Atelier" : "Kurz auf den Schreibtisch"
        return Button { desk.fox.toggle() } label: {
            Image(systemName: desk.fox.outside ? "pawprint.fill" : "pawprint")
                .foregroundStyle(desk.fox.outside ? Ink.green : Ink.dim).frame(width: 20)
        }.help("\(title) (⌘D)").accessibilityLabel(title)
    }

    private var sizeButton: some View {
        Button { desk.toggleSize() } label: {
            Image(systemName: desk.compact ? "arrow.up.left.and.arrow.down.right" : "arrow.down.right.and.arrow.up.left")
                .frame(width: 20)
        }.help("Kompaktansicht (⌘K)").accessibilityLabel(desk.compact ? "Vergrößern" : "Verkleinern")
    }

    private var navigation: some View {
        HStack(spacing: 4) {
            ForEach(desk.pages, id: \.self) { page in
                let selected = desk.page == page
                Button { desk.navigate(page) } label: {
                    VStack(spacing: 4) {
                        Image(systemName: page.symbol)
                            .font(.system(size: 17, weight: .medium))
                            .frame(height: 20)
                            .overlay(alignment: .topTrailing) {
                                if (page == .mail && desk.unread > 0) || (page == .home && desk.game.reward != nil) {
                                    Circle().fill(Ink.rust).frame(width: 8, height: 8)
                                }
                            }
                        Text(page.title).font(Ink.small.bold())
                    }
                    .frame(maxWidth: .infinity).frame(height: 44)
                    .foregroundStyle(selected ? Ink.green : Ink.dim)
                    .background(selected ? Ink.faint : .clear, in: RoundedRectangle(cornerRadius: Ink.radius))
                }
                .accessibilityAddTraits(selected ? .isSelected : [])
                .help("\(page.title) (⌘\((desk.pages.firstIndex(of: page) ?? 0) + 1))")
            }
        }
        .buttonStyle(SoftButton(quiet: true))
        .padding(.horizontal, 8).frame(height: 60)
        .overlay(alignment: .top) { Rule() }
    }
}

struct Atelier: View {
    @Bindable var desk: Desk
    private var game: Game { desk.game }
    var body: some View {
        VStack(spacing: 0) {
            StudioScene(place: game.place, outfit: game.outfit, sleeping: desk.sleeping && !desk.reminder.visible,
                        typing: desk.typing, reminding: desk.reminder.holdingWhip, away: desk.fox.outside,
                        fur: game.fur, machine: game.machine)
                .frame(width: 440, height: 222) // grid: ok double the 111-pixel artwork
                .overlay(alignment: .bottom) {
                    if desk.reminder.visible {
                        ReminderBanner(desk: desk)
                            .padding(.horizontal, 12).padding(.vertical, 4)
                            .background(Ink.paper, in: RoundedRectangle(cornerRadius: Ink.radius))
                            .padding(.horizontal, 16).padding(.bottom, 8)
                    }
                }
            stats
            VStack(spacing: 12) {
                if let reward = game.reward {
                    Text(game.minimalist ? "Ziel erreicht!" : "Auftrag geschafft!").font(Ink.title)
                    HStack {
                        Text("\(reward.words) Wörter  ·")
                        Money(value: reward.pay)
                        if reward.letter != nil { Label("Neue Post", systemImage: "envelope.fill") }
                    }
                    Button(game.minimalist ? "Zum Journal" : "Lohn abholen") {
                        desk.game.claim()
                        desk.navigate(game.minimalist ? .journal : reward.letter == nil ? .projects : .mail)
                    }.buttonStyle(SoftButton(primary: true))
                } else if let project = game.active {
                    progress(project)
                } else {
                    Text(game.minimalist ? "Was möchtest du schreiben?" : "Bereit für die nächste Geschichte?")
                        .font(Ink.title)
                    Button(game.minimalist ? "Wortziel setzen" : "Auftrag wählen") {
                        desk.navigate(game.minimalist ? .goals : .projects)
                    }.buttonStyle(SoftButton(primary: true))
                }
            }
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var stats: some View {
        HStack(spacing: 8) {
            Button { desk.navigate(.shop) } label: {
                Money(value: game.coins).frame(minWidth: 56, alignment: .leading)
            }.help("Münzen ausgeben")
            Spacer()
            if game.minimalist {
                Text("Heute \(game.todayWords)").font(Ink.small)
            } else {
                Button {
                    if desk.game.care() { desk.show("Eine Streicheleinheit für den Fuchs!") }
                    else { desk.show("Dein Fuchs ist rundum glücklich.") }
                } label: {
                    HStack(spacing: 4) {
                        PixelBadge(heart: true)
                        Text("\(game.mood) %").monospacedDigit()
                        Image(systemName: "plus.circle.fill").foregroundStyle(Ink.rust)
                    }
                }
                .help("Fuchs streicheln · ab 70 % Stimmung gibt es 20 % mehr Grundlohn")
                .accessibilityLabel("Stimmung \(game.mood) Prozent. Fuchs streicheln")
            }
            Spacer()
            HStack(spacing: 0) {
                Button { desk.navigate(.timer) } label: {
                    HStack(spacing: 4) {
                        Image(systemName: desk.save.clock.onBreak ? "cup.and.saucer.fill" : "timer")
                        Text(desk.save.clock.display(at: desk.now)).monospacedDigit()
                    }
                }.help("Timer einstellen (⌘T)")
                Button { desk.toggleTimer() } label: {
                    Image(systemName: desk.save.clock.running ? "pause.fill" : "play.fill").font(.caption)
                }.help("Timer starten oder anhalten").accessibilityLabel("Timer starten oder anhalten")
            }
        }
        .buttonStyle(SoftButton(quiet: true))
        .padding(.horizontal, 16)
        .frame(height: 44)
        .background(Ink.bar)
        .overlay(alignment: .bottom) { Rule() }
    }

    private func progress(_ project: Project) -> some View {
        let ratio = Double(game.words) / Double(project.words)
        return VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(game.minimalist ? "MEIN WORTZIEL" : "AKTUELLER AUFTRAG")
                        .font(.system(size: 10, weight: .heavy)).tracking(1.4).foregroundStyle(Ink.rust)
                    Text(project.title).font(Ink.title).lineLimit(1).help(project.title)
                }
                Spacer()
                if !game.minimalist {
                    HStack(spacing: 4) {
                        Text("+")
                        Money(value: game.payout(project))
                    }.help("Voraussichtlicher Lohn mit aktueller Stimmung")
                }
            }
            VStack(spacing: 8) {
                Gauge(fraction: ratio)
                HStack {
                    Text("\(game.words) / \(project.words) Wörter").monospacedDigit()
                    Spacer()
                    Text("\(game.partialKeys) / \(game.keysPerWord) Anschläge")
                        .font(Ink.small).foregroundStyle(Ink.dim).monospacedDigit()
                        .help("Gezählte Anschläge für das nächste geschätzte Wort.")
                }
            }
            HStack(spacing: 4) {
                Button { desk.navigate(.settings) } label: {
                    Label(desk.globalActive ? "In allen Apps" : "Nur im Atelier", systemImage: "keyboard")
                        .foregroundStyle(Ink.dim).font(Ink.small)
                }.buttonStyle(SoftButton(quiet: true)).help("Hier tippen oder Zählung für andere Apps aktivieren")
                Spacer()
                if desk.globalActive || desk.save.paused {
                    Button(desk.save.paused ? "Weiterzählen" : "Zählen anhalten") { desk.save.paused.toggle() }
                } else {
                    Button("In anderen Apps zählen") { desk.navigate(.settings) }
                        .buttonStyle(SoftButton(primary: true))
                }
            }
        }
    }
}

private struct MiniAtelier: View {
    let desk: Desk
    var body: some View {
        VStack(spacing: 0) {
            StudioScene(place: desk.game.place, outfit: desk.game.outfit, sleeping: desk.sleeping && !desk.reminder.visible,
                        typing: desk.typing, reminding: desk.reminder.holdingWhip, away: desk.fox.outside,
                        fur: desk.game.fur, machine: desk.game.machine)
                .frame(height: 160)
            if desk.reminder.visible {
                ReminderBanner(desk: desk).padding(.horizontal, 8).frame(height: 52)
            } else {
                status
            }
        }
    }

    private var status: some View {
        Button { desk.toggleSize() } label: {
            VStack(spacing: 4) {
                HStack {
                    if desk.save.paused {
                        Text("Zählung pausiert")
                    } else if desk.game.reward != nil {
                        Label("Geschafft!", systemImage: "checkmark.circle.fill")
                    } else if let project = desk.game.active {
                        Text("\(desk.game.words) / \(project.words) Wörter").monospacedDigit()
                    } else {
                        Text(desk.game.minimalist ? "Ziel setzen" : "Auftrag wählen")
                    }
                    Spacer()
                    if desk.save.clock.running {
                        Text(desk.save.clock.display(at: desk.now)).monospacedDigit()
                    } else {
                        Money(value: desk.game.coins)
                    }
                }
                if let project = desk.game.active {
                    Gauge(fraction: Double(desk.game.words) / Double(project.words))
                }
            }.padding(.horizontal, 8).contentShape(Rectangle())
        }
        .buttonStyle(SoftButton(quiet: true))
        .frame(height: 52).help("Atelier öffnen")
    }
}
