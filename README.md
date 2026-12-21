# Federfuchs

Eigenständiger, deutschsprachiger Schreibbegleiter für macOS 26. Diese Version verwendet ein eigenes Erscheinungsbild. Die im Auftrag erwähnten Screenshots und die SPEC.md lagen beim Aufbau des Prototyps nicht vor.

## Ausprobieren

Öffne `~/Applications/Federfuchs.app`. Das erste Projekt ist bereits aktiv. Tippe im Atelier, bis das erste Wort gezählt wird. Zu Beginn entsprechen fünf Anschläge einem geschätzten Wort. Das Atelier enthält keinen Texteditor.

* **In anderen Apps zählen** öffnet die Einstellungen. Aktiviere dort **In anderen Apps mitzählen** und erlaube Federfuchs in macOS unter **Datenschutz & Sicherheit → Eingabeüberwachung** den Zugriff. Starte die App neu, wenn macOS dazu auffordert. Danach kannst du beispielsweise in TextEdit schreiben.
* **⌘K** wechselt zwischen Atelier und Kompaktansicht. Die Stecknadel hält das Fenster im Vordergrund. **⌘P** pausiert die Zählung.
* **⌘,** öffnet die Einstellungen. Dort wechselst du zwischen Aufträgen und freiem Schreiben. Jeder Modus behält seinen Fortschritt. Münzen und Ausstattung sind gemeinsam.
* **⌘T** öffnet den Timer. Nach der Arbeitszeit läuft die Pause automatisch. Der Timer steuert die Zählung nicht.
* Über das Herz verbesserst du die Stimmung. Ab 70 Prozent erhöht sich der Grundlohn um 20 Prozent. Über **Talente** verbesserst du Tempo, Qualität und Umfang.
* Hole nach einem Auftrag den Lohn ab. Beim zweiten und fünften Abschluss gibt es Post. Öffne den Brief, um das Geschenk freizuschalten.
* Im freien Schreiben gibt es eine Münze pro Wort. Lege unter **Ziele** Titel, Wortzahl und Verhältnis fest. Das Journal zeigt abgeschlossene Ziele und den aktuellen Fortschritt.

## Daten auf dem Mac

Die App arbeitet offline. Sie speichert den Spielstand einschließlich selbst vergebener Zieltitel unter `~/Library/Application Support/Federfuchs/Spielstand.json`. Es gibt keine Steam- oder Cloud-Anbindung.

Im Atelier zählt ein lokaler Monitor Tastendrücke ohne Wiederholungen und Befehlstastenkürzel. Im Hintergrund ist die Zählung zunächst aus. Nach Aktivierung und macOS-Freigabe fragt Federfuchs den systemweiten Zähler für Tastendrücke ab. Nur Differenzen fließen in den Fortschritt ein. Es gibt keinen Zugriff auf Tastencodes oder Zeichen aus anderen Apps. Auch Korrekturen und Tastenkürzel können dort mitzählen. Die Zahlen sind Schätzungen.

## Bauen und prüfen

Swift 6.2 oder neuer, macOS 26, keine Paketabhängigkeiten. Im Projektordner ausführen.

```sh
./build.sh --open
tools/test.sh
tools/selftest.sh
tools/snap.sh
tools/grid-lint.sh
swift tools/check-layout.swift /tmp/Federfuchs-shots/*-layout.json
```

Die Tests verwenden temporäre Spielstände. Ein echter Wechsel in eine andere App mit erteilter Eingabeüberwachung bleibt ein manueller Test. Bei lokaler Ad-hoc-Signatur kann nach einem Neubau eine erneute Freigabe nötig sein.
