import SwiftUI
import FederfuchsKit

struct Options: View {
    @Bindable var desk: Desk
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker("Schreibmodus", selection: Binding(get: { desk.game.minimalist }, set: { desk.changeMode($0) })) {
                Text("Aufträge").tag(false)
                Text("Freies Schreiben").tag(true)
            }.pickerStyle(.segmented).labelsHidden()
            Text(desk.game.minimalist
                 ? "Eigene Ziele und eine Münze pro Wort. Dein Auftrag bleibt gespeichert."
                 : "Aufträge, Talente und Briefe. Eigene Wortziele findest du im freien Schreiben.")
                .font(Ink.small).foregroundStyle(Ink.dim).fixedSize(horizontal: false, vertical: true)
            Rule()
            Toggle("In anderen Apps mitzählen", isOn: Binding(get: { desk.save.global }, set: { desk.setGlobal($0) }))
            Text("Im Atelier kannst du direkt tippen. Für andere Apps gib Federfuchs die Eingabeüberwachung frei. Nur die Anzahl der Anschläge zählt. Texte werden weder gelesen noch gesendet.")
                .font(Ink.small).foregroundStyle(Ink.dim).fixedSize(horizontal: false, vertical: true)
            if desk.save.global {
                if desk.permitted {
                    Label("Eingabeüberwachung erlaubt", systemImage: "checkmark.circle").foregroundStyle(Ink.accent)
                } else {
                    HStack {
                        Text("Freigabe fehlt").foregroundStyle(Ink.rust)
                        Spacer()
                        Button("Systemeinstellungen öffnen") {
                            if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent") {
                                NSWorkspace.shared.open(url)
                            }
                        }
                    }
                }
            }
            Toggle("Zählung pausieren", isOn: $desk.save.paused)
            Rule()
            Toggle("Immer im Vordergrund", isOn: Binding(get: { desk.save.pinned }, set: { desk.setPinned($0) }))
            Button { desk.navigate(.reminders) } label: {
                HStack {
                    Image(systemName: "bell.fill")
                    Text("Schreiberinnerung & YouTube")
                    Spacer()
                    Text(desk.reminderSettings.enabled ? "\(desk.reminderSettings.minutes) Min." : "Aus")
                    Image(systemName: "chevron.right")
                }
            }
            Button { desk.navigate(.debug) } label: {
                HStack {
                    Image(systemName: "ladybug.fill")
                    Text("Debug-Modus")
                    Spacer()
                    Text("⇧⌘D")
                    Image(systemName: "chevron.right")
                }
            }
        }.toggleStyle(.switch).controlSize(.small)
    }
}

struct TimerPage: View {
    @Bindable var desk: Desk
    var clock: FocusClock { desk.save.clock }

    var body: some View {
        VStack(spacing: 20) {
            Picker("Phase", selection: Binding(get: { clock.onBreak }, set: {
                desk.save.clock.reset()
                desk.save.clock.onBreak = $0
            })) {
                Text("Fokus").tag(false)
                Text("Pause").tag(true)
            }.pickerStyle(.segmented).labelsHidden().disabled(clock.running)
            Text(clock.display(at: desk.now)).monospacedDigit()
                .font(.system(size: 52, weight: .bold, design: .rounded)).foregroundStyle(Ink.accent)
            HStack {
                Button(clock.running ? "Anhalten" : clock.paused == nil ? "Starten" : "Fortsetzen") {
                    desk.toggleTimer()
                }.buttonStyle(SoftButton(primary: true))
                Button("Zurücksetzen") { desk.save.clock.reset() }
            }
            Rule()
            VStack(spacing: 12) {
                Stepper("Fokus   ·   \(clock.work) Min.", value: $desk.save.clock.work, in: 1...120)
                Stepper("Pause   ·   \(clock.rest) Min.", value: $desk.save.clock.rest, in: 1...60)
            }.disabled(clock.running || clock.paused != nil)
            Text("Nach dem Fokus beginnt die Pause automatisch. Ein Ton kündigt jeden Wechsel an. Das Zählen läuft unabhängig vom Timer.")
                .font(Ink.small).foregroundStyle(Ink.dim).fixedSize(horizontal: false, vertical: true)
        }
    }
}
