# Federfuchs

Ein deutschsprachiger Schreibbegleiter mit einem selbst gezeichneten Pixelfuchs für macOS 26. Die erwähnte Referenz-ZIP und die SPEC.md lagen beim Aufbau nicht vor. Federfuchs hat ein eigenes Erscheinungsbild.

## Ausprobieren

Öffne `~/Applications/Federfuchs.app`. Bei einem neuen Spiel ist der erste Auftrag bereits aktiv. Tippe im Atelier oder schreib in deinem gewohnten Editor. Zu Beginn entsprechen fünf Anschläge einem geschätzten Wort.

* **⌘,** öffnet die Einstellungen. Dort wechselst du zwischen Aufträgen und freiem Schreiben. Jeder Modus behält seinen Fortschritt. Münzen und Ausstattung teilen sich beide.
* **In anderen Apps mitzählen** braucht die macOS-Freigabe unter **Datenschutz & Sicherheit → Eingabeüberwachung**. Starte Federfuchs neu, wenn macOS dazu auffordert.
* **⌘D** oder die Pfote lässt den Fuchs für drei Sekunden neben dem Fenster stehen. Er springt von selbst zurück, beim Tippen auch früher. Während der Vorwarnung bleibt er im Atelier. Nur beim Peitschenschlag gegen einen Tab springt er kurz zum Ziel und direkt wieder zurück. Der Fuchs lässt Klicks durch.
* **⌘K** wechselt zur Kompaktansicht und zurück. Die Stecknadel hält das Fenster im Vordergrund. **⌘P** pausiert die Zählung.
* **⌘T** öffnet den Timer. Nach der Arbeitszeit läuft die Pause automatisch. Die Zählung läuft unabhängig vom Timer.
* Über das Herz verbesserst du die Stimmung. Ab 70 Prozent erhöht sich der Grundlohn um 20 Prozent. Über **Talente** verbesserst du Tempo, Qualität und Umfang.
* Hole nach einem Auftrag den Lohn ab. Beim zweiten und fünften Abschluss gibt es Post. Öffne den Brief, um das Geschenk freizuschalten.
* Im freien Schreiben gibt es eine Münze pro Wort. Lege unter **Ziele** Titel, Wortzahl und Verhältnis fest. Das Journal zeigt abgeschlossene Ziele und den aktuellen Fortschritt.

## Im Laden

**Orte → Draußen** zeigt Palmenstrand, Weltraum, Gipfelwiese und Vulkanstrand. Unter **Outfits → Neue Hüte** findest du Krone, Sonnenhut, Piratenhut und Zylinder. **Fellfarben → Bunte Farben** ergänzt die Naturfarben um Rosé und Eisblau. Die Pfote nimmt Hut und Fellfarbe mit auf den Desktop. **Maschinen** erhöhen den Grundlohn von Aufträgen je nach Modell um 10, 20 oder 35 Prozent. Ein Wechsel nach Projektabschluss ändert den feststehenden Lohn nicht.

## Schreiberinnerung und YouTube

Unter **Einstellungen → Schreiberinnerung & YouTube** stellst du die Wartezeit von 1 bis 60 Minuten ein. Öffne Chrome oder Safari, klicke neben dem Browser auf **Freigeben** und bestätige in macOS den Zugriff. Die Freigabe kannst du unter **Datenschutz & Sicherheit → Automation** widerrufen.

Der erste gezählte Anschlag in einem aktiven Auftrag oder Wortziel aktiviert die Erinnerung. Bleib im Atelier oder in der Kompaktansicht. Zum Schreiben in einem anderen Fenster aktiviere die globale Zählung und lass Federfuchs sichtbar. Im Hintergrund braucht die automatische Erinnerung die Eingabeüberwachung. Verlassen des Ateliers, ausgeblendete Fenster, pausierte Zählung, Timerpausen und ein Abschluss stoppen den Ablauf. Danach startet er mit dem nächsten gezählten Anschlag.

Nach zunächst fünf Minuten ohne Anschlag kommt der Fuchs mit der Peitsche. Bei aktivierter YouTube-Funktion und laufendem Browser bleiben 15 Sekunden, um durch Tippen oder **Abbrechen** zu stoppen. Anschließend prüft Federfuchs die Tabs der freigegebenen Browser. Die Peitschenspitze zielt auf die Position des Tabs. In einem sichtbaren Browser wird sie anhand der Fenstergeometrie geschätzt oder bei vorhandener Bedienungshilfe aus der Tab-Leiste ermittelt. Bei verdeckten Tabs zeigt der Fuchs ein kleines YouTube-Schild. Den Schließbefehl erhält direkt der Tab, dessen Adresse beim Schlag erneut geprüft wird. Die App simuliert dafür keine Mausklicks. YouTube Music und Studio bleiben offen.

## Debug-Modus

Bei aktivem Federfuchs öffnest du mit **⇧⌘D**, über **Federfuchs → Debug-Modus** oder über das Zahnrad die Testansicht.

* **Peitsche am Beispieltab** zeigt die Bewegung mit einem fiktiven Tab. Dabei gibt es keinen Browserzugriff. **Tippen** und **Schlafen** zeigen die Animationen ohne Fortschritt.
* **Echte YouTube-Tabs** funktioniert auch ohne Auftrag. **15 s Countdown** startet die Vorwarnung. **Jetzt …** öffnet eine Bestätigung zum sofortigen Schließen aller passenden Tabs in freigegebenen Browsern. Speichere dort zuerst offene Eingaben.
* **Testspiel** bietet einen Laden mit 5.000 Münzen, einen Auftrag und ein Wortziel jeweils einen Anschlag vor dem Ende, einen Abschluss, einen Brief mit Geschenk und einen Timer kurz vor der Pause. Das Testspiel bleibt im Arbeitsspeicher. **Test beenden** oben im Fenster holt deinen eigenen Spielstand zurück. Während des Testspiels ist das automatische Schließen von Tabs aus.

## Daten auf dem Mac

Die App speichert den Spielstand einschließlich selbst vergebener Zieltitel unter `~/Library/Application Support/Federfuchs/Spielstand.json`. Es gibt keine Steam- oder Cloud-Anbindung. Tab-Adressen werden für das Schließen kurz lokal abgefragt, weder gespeichert noch verschickt. Der Browserzugriff erfordert eine gesonderte macOS-Freigabe.

Im Atelier zählt ein lokaler Monitor Tastendrücke ohne Wiederholungen und Befehlstastenkürzel. Nach Aktivierung und Freigabe fragt Federfuchs im Hintergrund den systemweiten Zähler für Tastendrücke ab. Nur Differenzen fließen in den Fortschritt ein. Federfuchs erfasst keine Tastencodes oder Zeichen aus anderen Apps. Korrekturen und Tastenkürzel können dort mitzählen. Die Zahlen sind Schätzungen.

## Bauen und prüfen

Swift 6.2 oder neuer, macOS 26, keine Paketabhängigkeiten. Im Projektordner ausführen.

```sh
./build.sh --open
tools/test.sh
tools/test.sh -c release
tools/selftest.sh
tools/snap.sh
tools/grid-lint.sh
swift tools/check-layout.swift /tmp/Federfuchs-shots/*-layout.json
```

Tests und Screenshots verwenden temporäre Spielstände und einen simulierten Browser. Der Apple-Events-Test schickt echte Ereignisse ausschließlich an den eigenen Testprozess. Ein Test mit persönlichen Browserfenstern oder in einem externen Editor benötigt die jeweilige macOS-Freigabe. Nach einem lokal signierten Neubau kann eine erneute Freigabe nötig sein.
