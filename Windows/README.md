# Federfuchs für Windows

Federfuchs ist ein kleiner Schreibbegleiter für Windows x64. Der Fuchs tippt mit dir, ruht sich bei Inaktivität aus und verdient Münzen für erledigte Aufträge und freie Schreibziele. Die Windows-Version verwendet WinUI und .NET 10.

## Starten

Das [Windows-Setup](https://github.com/comvx/federfuchs/raw/refs/heads/main/Downloads/Federfuchs-Windows-x64.exe) installiert die App für dein Konto und legt im Startmenü eine Verknüpfung an. Du brauchst kein separat installiertes .NET SDK zum Spielen. Die optionale Erweiterung liegt im Unterordner `BrowserExtension` von `%LOCALAPPDATA%\Programs\Federfuchs`.

Wenn du mit der portablen ZIP-Datei aus dem Quellcode arbeitest, gehe so vor.

1. Entpacke die **gesamte** Datei `Federfuchs-win-x64.zip` in einen dauerhaften Ordner, auf den dein Benutzerkonto zugreifen kann.
2. Öffne `Federfuchs-win-x64\Federfuchs.exe`. Die DLLs, Ressourcen und der Ordner `Assets` gehören zur App. Verschiebe sie nur gemeinsam. Das Paket enthält die .NET-Laufzeit und die Windows-App-SDK-Komponenten.
3. Der erste Auftrag ist bereits aktiv. Wenn du in einem anderen Programm schreibst, aktiviere in den Einstellungen **Systemweit zählen**. Anfangs ergeben fünf Anschläge ein geschätztes Wort. Bei einer Belohnung holst du den Lohn ab und wählst den nächsten Auftrag.
4. Mit den Münzen kaufst du Verbesserungen, Orte, Outfits, Fellfarben und Schreibmaschinen. Briefe mit besonderen Geschenken können nach dem Abschluss eines Auftrags eintreffen. Im freien Modus legst du eigene Ziele und das Verhältnis von Anschlägen zu Wörtern fest. Beide Modi behalten ihren Fortschritt.

| Tastenkürzel | Funktion |
| --- | --- |
| Strg + 1 bis Strg + 5 | Menüseite auswählen |
| Strg + K | Kompaktansicht umschalten, auch per Doppelklick zurück |
| Strg + P | Zählung pausieren oder fortsetzen |
| Strg + T | Timer aufrufen |
| Strg + D | Für drei Sekunden auf den Desktop springen |
| Strg + Umschalt + D | Debug-Ansicht öffnen |

## Spielstand und Eingaben

Der lokale Spielstand liegt unter `%LOCALAPPDATA%\Federfuchs\Spielstand.json`. Er enthält unter anderem Fortschritt, Inventar, die von dir vergebenen Namen freier Ziele, Journal und Einstellungen. Für eine Sicherung beende die App und kopiere die Datei. Beim Wechsel auf eine neue Version bleibt der Spielstand außerhalb des Programmordners erhalten.

Das systemweite Zählen ist freiwillig. Windows liefert dafür Tastaturereignisse über Raw Input. Der Zähler wertet den Gerätetyp und den Tastendruck aus, verwirft den Ereignispuffer und übergibt dem Spiel eine Anzahl. Es wird kein getippter Text aus anderen Apps aufgezeichnet. Die Wortzahl ist deshalb eine Schätzung. Auch Anschläge außerhalb deines Schreibprogramms können mitzählen. Schalte die Funktion in den Einstellungen aus, wenn du das vermeiden möchtest.

## Optionale YouTube-Pause

Für normales Schreiben brauchst du keine Erweiterung. Wenn du **YouTube schließen** nutzen möchtest, lies zuerst die [Anleitung der Browsererweiterung](BrowserExtension/README.md). Die Erweiterung kann offene YouTube-Tabs im verbundenen Profil schließen. **Ungespeicherte Inhalte auf diesen Seiten können verloren gehen.**

1. Lade die entpackte Erweiterung aus `BrowserExtension\addon` in Chrome oder Edge. Kopiere die vom Browser angezeigte Erweiterungs-ID.
2. Öffne PowerShell im Programmordner. Ersetze die Beispiel-ID und führe den passenden Registrierungsbefehl unter deinem normalen Windows-Konto aus. Für Edge verwendest du `-EdgeId` anstelle von `-ChromeId`.

```powershell
.\BrowserExtension\Register.ps1 -HostPath '.\BrowserExtension\Host\Federfuchs.BrowserHost.exe' -ChromeId 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'
```

3. Aktiviere in Federfuchs die Schreiberinnerung und **YouTube schließen**. Klicke im gewünschten Browserprofil auf die Erweiterung. Das Abzeichen **AN** zeigt die Verbindung. Nach einem Neustart oder einer Trennung verbindest du das Profil erneut.
4. Während der regulären Vorwarnung von 15 Sekunden bricht ein gezählter Tastendruck den Vorgang ab. Die Erweiterung prüft die Seite unmittelbar vor dem Schließen erneut. Tab-Adressen und Titel bleiben im Browser. Die Kommunikation läuft über einen lokalen Host und eine Pipe für dein Benutzerkonto.

Das Build-Skript registriert keine Browserkomponenten. Bei einem Wechsel des Installationspfads musst du den Host erneut registrieren. Zum Entfernen deaktiviere die Funktion, entferne die Erweiterung und starte `.\BrowserExtension\Register.ps1 -Remove`.

## Aus dem Quellcode bauen

Verwende auf Windows x64 das **.NET 10 SDK** und die mitgelieferte Windows PowerShell oder PowerShell 7. Die Projekte beziehen ihre Abhängigkeiten beim ersten Build über NuGet. Die fertigen Pixelgrafiken liegen im Quellbaum. Du benötigst weder Swift noch einen Mac, Visual Studio oder Node.js für den Build.

Beende eine laufende Kopie aus dem Ausgabeordner. Öffne PowerShell im Quellordner `Windows` und führe aus

```powershell
dotnet --version
.\build.ps1
```

Das Skript führt die .NET-Tests aus und veröffentlicht App und Browserhost als eigenständige Release-Builds für `win-x64`. Mit `.\build.ps1 -SkipTests` überspringst du die Tests. Ein neuer Build ersetzt die vorherige Ausgabe. Bewahre dort keine eigenen Dateien auf.

- Die App liegt unter `artifacts\Federfuchs-win-x64\Federfuchs.exe`.
- Der optionale Host liegt unter `artifacts\Federfuchs-win-x64\BrowserExtension\Host\Federfuchs.BrowserHost.exe`.
- Zum Weitergeben dient `artifacts\Federfuchs-win-x64.zip`.

## Tests

Du kannst die Tests auch einzeln im Quellordner `Windows` starten.

```powershell
dotnet run --project Federfuchs.Core.Tests -c Release
dotnet run --project BrowserExtension\tests\BridgeTest.csproj -c Release
```

Die erste Gruppe prüft unter anderem Aufträge, Belohnungen, freie Ziele, Zeitsteuerung und Spielstände. Die zweite Gruppe simuliert Browserprofile mit lokalen Testprozessen und einer eigenen Pipe. Für zusätzliche Prüfungen der Erweiterung ist Node.js optional.

```powershell
node --test BrowserExtension/tests/worker.test.cjs
```

Die Tests öffnen keine Browser und prüfen keine echte Windows-Oberfläche. Auf einem Windows-Rechner solltest du zusätzlich den Start aus dem entpackten ZIP, die Darstellung bei deiner Bildschirmskalierung, das Umschalten der Ansichten, das freiwillige Zählen in einer zweiten App sowie das Wiederherstellen des Spielstands prüfen. Teste die Browserfunktion ausschließlich mit entbehrlichen Tabs.
