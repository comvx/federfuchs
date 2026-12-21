import SwiftUI
import FederfuchsKit

struct ReminderBanner: View {
    let desk: Desk
    private var reminder: ReminderController { desk.reminder }

    var body: some View {
        HStack(spacing: 4) {
            Group {
                switch reminder.stage {
                case .warning(let seconds):
                    Text("YouTube schließen in \(seconds) s").monospacedDigit()
                case .closing:
                    Text(reminder.previewing ? "Probelauf · Kein echter Tab" :
                            reminder.away ? "Fuchs unterwegs …" : "YouTube-Tabs prüfen …")
                default:
                    Text(reminder.message ?? "Zeit zum Weiterschreiben!")
                }
            }
            .font(Ink.small.bold()).foregroundStyle(Ink.rust)
            Spacer(minLength: 0)
            if reminder.permissionNeeded {
                Button("Einrichten") { desk.navigate(.reminders) }
            }
            Button { reminder.reset() } label: {
                if case .warning = reminder.stage {
                    Text("Abbrechen")
                } else {
                    Image(systemName: "xmark")
                }
            }.accessibilityLabel("Erinnerung abbrechen")
        }
        .lineLimit(1).minimumScaleFactor(0.85)
    }
}

struct ReminderOptions: View {
    @Bindable var desk: Desk

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Toggle("Fuchs mit Peitsche", isOn: $desk.reminderSettings.enabled)
                Spacer()
                Button("Probelauf") {
                    desk.navigate(.home)
                    desk.reminder.preview()
                }.help("Animation mit einem Beispieltab testen")
            }
            Group {
                Stepper("Nach \(desk.reminderSettings.minutes) Min. ohne Tippen",
                        value: $desk.reminderSettings.minutes, in: 1...60)
                Text("Die Zeit läuft ab dem ersten Anschlag im Atelier. In Pausen und ohne laufende Aufgabe bleibt die Peitsche weg.")
                    .font(Ink.small).foregroundStyle(Ink.dim)
                Rule()
                Toggle("YouTube-Tabs schließen", isOn: $desk.reminderSettings.closeYouTube)
                    .disabled(desk.testingGame)
                if desk.testingGame {
                    Text("Im Testspiel bleibt das automatische Schließen aus.")
                        .font(Ink.small).foregroundStyle(Ink.dim)
                }
                if desk.reminderSettings.closeYouTube {
                    Text("Nach 15 Sekunden Vorwarnung schließt der Fuchs nur YouTube-Tabs in freigegebenen Browsern. Tippen bricht ab. Tab-Adressen werden lokal geprüft und nicht gespeichert.")
                        .font(Ink.small).foregroundStyle(Ink.dim)
                    BrowserPermissions(browsers: desk.reminder.browsers, enabled: desk.reminderSettings.enabled)
                }
            }.disabled(!desk.reminderSettings.enabled)
        }
        .toggleStyle(.switch)
        .fixedSize(horizontal: false, vertical: true)
    }
}

struct BrowserPermissions: View {
    let browsers: BrowserAccess
    var enabled = true
    @State private var access: [VideoBrowser: VideoBrowser.Permission] = [:]
    @State private var asking: VideoBrowser?

    var body: some View {
        VStack(spacing: 4) {
            ForEach(VideoBrowser.allCases, id: \.self) { browser in
                HStack {
                    Text(browser.name)
                    Spacer()
                    permissionButton(browser)
                }.frame(minHeight: 28)
            }
        }
        .task {
            while !Task.isCancelled {
                if asking == nil && enabled {
                    let running = browsers.running()
                    for browser in VideoBrowser.allCases {
                        if let target = running.first(where: { $0.browser == browser }) {
                            let permission = await browsers.authorize(target, false)
                            if asking == nil { access[browser] = permission }
                        } else {
                            access[browser] = .unavailable
                        }
                    }
                }
                do { try await Task.sleep(for: .seconds(3)) } catch { return }
            }
        }
    }

    @ViewBuilder private func permissionButton(_ browser: VideoBrowser) -> some View {
        if asking == browser {
            Text("Freigabe ausstehend …").font(Ink.small)
        } else {
            switch access[browser] {
            case .granted:
                Label("Erlaubt", systemImage: "checkmark.circle.fill").foregroundStyle(Ink.accent)
            case .needsConsent:
                Button("Freigeben") {
                    guard let target = browsers.running().first(where: { $0.browser == browser }) else { return }
                    asking = browser
                    Task {
                        access[browser] = await browsers.authorize(target, true)
                        asking = nil
                    }
                }.disabled(asking != nil)
            case .denied:
                Button("Automation öffnen") {
                    if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Automation") {
                        NSWorkspace.shared.open(url)
                    }
                }
            case .unavailable:
                Text("Zum Freigeben Browser starten").font(Ink.small).foregroundStyle(Ink.dim)
            case nil:
                Text("Zugriff prüfen …").font(Ink.small).foregroundStyle(Ink.dim)
            }
        }
    }
}
