# Project guidelines

Keep game logic and UI in the `tetris/` module. Use `src/common/` for game logic, shared UI and platform-independent tests. Keep UIKit views in `src/ios/` and Android code in `src/android/`. The native apps live in `iosApp/` and `androidApp/`.

Consult the [architecture decision records](docs/adr/README.md) when changing how the modules fit together.
