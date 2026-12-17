# Project guidelines

Keep game logic and UI in the `tetris/` module. Use `src/common/` for game logic and shared UI and `src/apple/` for code shared by iOS and macOS. Keep UIKit views in `src/ios/`, macOS host tests in `src/darwin/` and Android code in `src/android/`. The native apps live in `iosApp/` and `androidApp/`.

Consult the [architecture decision records](docs/adr/README.md) when changing how the modules fit together.
