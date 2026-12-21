# Federfuchs

SwiftPM app for macOS 26. No external dependencies. See README.md for build and check commands. Run tools/test.sh to include the Swift Testing search paths with the Command Line Tools.

- Sources/FederfuchsKit contains the game rules and data. Tests live in Tests/FederfuchsKitTests.
- Sources/Federfuchs/App.swift owns the NSPanel and native menus. Models.swift owns the clock, keyboard counter, settings and local JSON file.
- Sources/Federfuchs/Artwork draws the original pixel scenes. Design rules are in design/DESIGN-SYSTEM.md.
- tools/selftest.sh and tools/snap.sh target the installed app. Set APP_BIN to test a different binary. Keep test stores in a new directory under /tmp.
- Keep the input counter opt-in. Do not capture text or key codes from other apps.
- After changing menus verify the numbered navigation shortcuts in both modes and check ⌘K, ⌘P, ⌘T and ⌘, from the active panel.
