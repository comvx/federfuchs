# Optionales Windows-Installationsprogramm

Für den normalen Windows-Build und das portable ZIP genügt das .NET 10 SDK. Wer zusätzlich die Setup-Datei erzeugen möchte, benötigt Python 3.9 oder neuer und NSIS 3 mit `makensis`. Das Hilfsskript verwendet nur die Python-Standardbibliothek.

## Unter Windows

Öffne PowerShell im Ordner `Windows`. Der erste Befehl erzeugt den vollständigen Programmordner. Den zweiten kannst du auch separat ausführen, wenn der Programmordner bereits existiert.

```powershell
.\build.ps1
py -3 .\tools\make-installer.py
```

Wenn `makensis.exe` nicht im Suchpfad liegt, gib den Pfad ausdrücklich an.

```powershell
py -3 .\tools\make-installer.py --makensis 'C:\Program Files (x86)\NSIS\makensis.exe'
```

## Unter macOS oder Linux

Stelle den fertigen Ordner `Windows/artifacts/Federfuchs-win-x64` bereit. Starte den Befehl im Stammordner des Repositorys.

```sh
python3 Windows/tools/make-installer.py
```

Die Ausgabe ist `Downloads/Federfuchs-Windows-x64.exe`. Die Optionen `--source` und `--output` erlauben abweichende Pfade. Das Skript erstellt beim Kompilieren die Liste der zu installierenden und zu entfernenden Dateien aus demselben Quellordner. Verwende dafür nur eine saubere Veröffentlichung ohne private Dateien.

## Installation und Entfernung

Das deutschsprachige Setup installiert Federfuchs für das angemeldete Konto unter `%LOCALAPPDATA%\Programs\Federfuchs` und legt eine Verknüpfung im Startmenü an. Es startet die App nicht automatisch. Die Browsererweiterung liegt im Unterordner `BrowserExtension` und bleibt ohne manuelle Einrichtung inaktiv.

Beende Federfuchs vor einem Update oder vor der Deinstallation. Wenn du die Browsererweiterung eingerichtet hast, folge vor dem Entfernen der App dem Abschnitt „Entfernen“ in [BrowserExtension/README.md](BrowserExtension/README.md). Windows kann Federfuchs über „Installierte Apps“ entfernen. Das Deinstallationsprogramm löscht die im Paket aufgeführten Dateien und entfernt leere Programmordner. Es lässt den Spielstand unter `%LOCALAPPDATA%\Federfuchs` unberührt.
