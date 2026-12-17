# Contributing

## Report a bug

Open an issue with the steps to reproduce the problem, what you expected, and what happened. For an app bug, include the platform, OS version, and whether you used a device or a simulator. For a build failure, include the command, SDK version, and error message.

## Make and test a change

If your change affects how modules fit together, consult the [architecture decision records](docs/adr/README.md).

Add unit tests for shared game logic and platform bindings. See the [testing convention](docs/conventions.md).

With the Cangjie SDK active, run `cjpm test` from the repository root. The workspace [build script](build.cj) generates the module manifest before testing. Edit the [template](tetris/cjpm.toml.in) to change it.

On macOS, CJPM selects [Darwin tests](tetris/src/darwin/) by default. These cover the game rules, session, gestures, redraw, layout, previews and the Apple adapter. To test the Android adapter on the same host, disable automatic feature selection so CJPM selects only the Android product.

```sh
cjpm test
cjpm test --no-feature-deduce --enable-features os.android
```

Run `cjpm bench --filter 'BoardDrawingBench.*'` to measure shared drawing with a full board and a single-cell clip. The callbacks count drawing requests. The timings exclude UIKit, Android Canvas and native interop. Run benchmarks and mobile builds sequentially because they share the generated manifest.

These tests do not require a simulator or an Android SDK. Build the native apps separately to check [interop and linking](docs/sdk-issues.md#common-and-specific-source-sets).

## Submit a pull request

Use Conventional Commits, for example `fix: keep the active piece inside the board`. To check messages locally, install Cocogitto and run `git config core.hooksPath .githooks` once per clone.

In the pull request, explain what changed and why, link the related issue if there is one, and describe how you verified the change.

## Rebuild the iOS font

Ordinary builds use the checked-in Plum Arcade font.

To rebuild Plum Arcade, install `fonttools==4.60.2` in a Python environment and run `python3 scripts/game_font.py` from the repository root. Keep the filename in `iosApp/Info.plist` and the PostScript name in `theme.cj` in sync with the generator.
