# YouTube-Pause für Chrome und Edge

Die Erweiterung ist optional. Sie verbindet genau das Browserprofil, in dem du auf das Federfuchs-Symbol klickst. Federfuchs kann nach der Schreibpause passende Tabs schließen. **Ungespeicherte Inhalte können dabei verloren gehen.** Lass die Funktion ausgeschaltet, wenn du das vermeiden möchtest.

## Einrichten

1. Bewahre die entpackte Erweiterung und den veröffentlichten Ordner mit `Federfuchs.BrowserHost.exe` dauerhaft lokal auf. Falls du aus dem Quellcode baust, findest du unten den Befehl zum Veröffentlichen.
2. Öffne `chrome://extensions` oder `edge://extensions`. Aktiviere den Entwicklermodus. Wähle „Entpackte Erweiterung laden“ und dann den Unterordner **addon**, in dem die `manifest.json` liegt. Lies die Berechtigungen und kopiere die 32-stellige Erweiterungs-ID aus der Übersicht.
3. Öffne eine normale PowerShell ohne Administratorrechte im Ordner `BrowserExtension`. Ersetze den Beispielpfad und die Beispiel-ID durch deine Werte. Mit `-WhatIf` kannst du die geplanten Änderungen vorher ansehen.

```powershell
.\Register.ps1 -HostPath 'C:\Apps\Federfuchs\BrowserHost\Federfuchs.BrowserHost.exe' -ChromeId 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'
```

Für Edge verwende `-EdgeId` mit der ID aus Edge. Du kannst beide Parameter zusammen angeben und mehrere IDs desselben Browsers durch Kommas trennen. Jeder Aufruf ersetzt die erlaubten IDs des angegebenen Browsers. Wiederhole die Registrierung, wenn sich ein Pfad oder eine ID ändert.

4. Starte Federfuchs und aktiviere das Schließen von YouTube-Tabs. Klicke dann im gewünschten Profil auf das Erweiterungssymbol. **AN** zeigt die aktive Verbindung an. Ein weiterer Klick trennt sie. Nach dem Neustart des Browsers, nach dem Beenden der App oder nach dem Ausschalten der Funktion ist ein erneuter Klick nötig. Für weitere Profile oder einen zweiten Browser wiederhole den Klick dort.
5. Bleibt **AN** aus, prüfe die Registrierung, die ID, den vollständigen Pfad und ob Federfuchs die Funktion aktiviert hat. Prüfe unter „Websitezugriff“ die Freigaben für YouTube. Starte Browser und App unter demselben Windows-Konto mit normalen Benutzerrechten.

## Ablauf und Grenzen

- Die Erweiterung hat nur die Berechtigung für Native Messaging und HTTP/HTTPS auf den fünf Hosts `youtube.com`, `www.youtube.com`, `m.youtube.com`, `youtu.be` und `www.youtu.be`. Sie enthält keine Inhaltsskripte, liest keine Seiteninhalte und verwendet keine Netzwerkverbindung. Private Fenster, YouTube Music und Studio sind ausgenommen.
- Beim Auftrag der App prüft die Erweiterung die Tabs im eigenen Profil. Sie behält nur kurzlebige Tab- und Fensterkennungen für die jeweilige Runde. Tab-Adressen und Titel werden weder gespeichert noch an den Host oder die App gesendet.
- An die App gehen eine zufällige Auftragskennung, eine laufende Nummer, Fensterposition und -größe, Fensterfokus, Position und Anzahl der Tabs sowie das Ergebnis des vorherigen Schritts. Die App schickt kurze Steuerbefehle. Der Host erlaubt nur diese Nachrichten und verbindet den Browser über Standardein- und -ausgabe mit der lokalen Pipe `Federfuchs.YouTube.v1` des aktuellen Benutzers.
- Direkt vor dem Schließen prüft die Erweiterung die Tab-Kennung, Position, das Fenster und die aktuelle Adresse erneut. Beim Navigieren oder Verschieben während der Animation wird der betroffene Tab übersprungen. Ein Abbruch verhindert weitere Schließbefehle. Ein schon an den Browser übermittelter Schließbefehl ist nicht mehr widerrufbar.
- Die Freigabe gilt für die angegebene Erweiterungs-ID. Verwende ausschließlich die eigene ID und den selbst gebauten oder vertrauenswürdigen Host. Die Pipe beschränkt den Zugriff auf das Windows-Konto. Sie unterscheidet nicht zwischen Programmen desselben Kontos.

## Entfernen

Deaktiviere die Funktion in Federfuchs und entferne die Erweiterung aus den Browserprofilen. Führe anschließend im selben Ordner aus

```powershell
.\Register.ps1 -Remove
```

Das Skript entfernt die von ihm gesetzten Standardwerte für beide Browser unter `HKCU\Software\Google\Chrome\NativeMessagingHosts\com.federfuchs.youtube` und `HKCU\Software\Microsoft\Edge\NativeMessagingHosts\com.federfuchs.youtube` sowie die eigenen Manifestdateien `Chrome.json` und `Edge.json` unter `%LOCALAPPDATA%\Federfuchs\NativeMessaging`. Leere Schlüssel und Ordner dürfen bestehen bleiben. Die Programmdateien kannst du danach löschen.

## Aus Quellcode bauen und lokal prüfen

Führe im Ordner `Windows` mit .NET 10 SDK den folgenden Befehl aus. Auf einem Windows-ARM-Gerät ersetze `win-x64` durch `win-arm64`. Der Host erscheint im Ordner `artifacts\BrowserHost`.

```powershell
dotnet publish Federfuchs.BrowserHost -c Release -r win-x64 --self-contained true -o artifacts\BrowserHost
```

Die Tests verwenden ausschließlich synthetische Browserereignisse und zwei lokale Testprozesse. Sie erfordern weder Browser noch Registrierung. Für jeden Testlauf wird eine separate Pipe mit einer zufälligen Kennung verwendet.

```powershell
node --test BrowserExtension/tests/worker.test.cjs
dotnet run --project BrowserExtension/tests/BridgeTest.csproj
```
