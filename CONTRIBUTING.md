# Contributing

## Report a bug

Open an issue with the steps to reproduce the problem, what you expected, and what happened. For an app bug, include the platform, OS version, and whether you used a device or a simulator. For a build failure, include the command, SDK version, and error message.

## Make and test a change

If your change affects how modules fit together, consult the [architecture decision records](docs/adr/README.md).

Add unit tests for shared game logic and platform bindings. See the [testing convention](docs/conventions.md).

With the Cangjie SDK active, run `cjpm test` from the repository root. The workspace [build script](build.cj) generates the module manifest before testing. Edit the [template](tetris/cjpm.toml.in) to change it.

Host tests compile [common](tetris/src/common/) with [host adapters](tetris/src/host/) that record display updates. Edit tests in `src/common/` because the build hook regenerates the copies in `tetris/target/host/`. Run `cd androidApp && ./gradlew :app:connectedDebugAndroidTest` with an arm64 device or emulator to exercise the exported Java view.

Run `cjpm bench --filter 'BoardDrawingBench.*'` to measure shared drawing with a full board and a single-cell clip. The callbacks count drawing requests. The timings exclude UIKit, Android Canvas and native interop. Run benchmarks and mobile builds sequentially because they share the generated manifest.

The common tests do not require a simulator or an Android SDK. Build the native apps separately to check [interop and linking](docs/sdk-issues.md#common-and-specific-source-sets).

## Build on Linux x86-64

Use the Cangjie Android SDK for both targets. The commands below were tested with nightly `1.3.0-alpha.20261203001009`, JDK 17, Android SDK Platform 37.0 and NDK `30.0.16248370`. Set `ANDROID_HOME` or configure `sdk.dir` in `androidApp/local.properties`.

```bash
source /path/to/cangjie-android/envsetup.sh
cjpm build
cjpm test
(cd androidApp && ./gradlew :app:assembleDebug :app:assembleRelease)
```

The host build produces shared libraries for the common code. Gradle builds arm64-v8a APKs under `androidApp/app/build/outputs/apk/`. To select the Android compiler independently of the shell, pass `-PcangjieHome=/path/to/cangjie-android` to Gradle.

## Submit a pull request

Use Conventional Commits, for example `fix: keep the active piece inside the board`. To check messages locally, install Cocogitto and run `git config core.hooksPath .githooks` once per clone.

In the pull request, explain what changed and why, link the related issue if there is one, and describe how you verified the change.

## Rebuild the iOS font

Ordinary builds use the checked-in Plum Arcade font.

To rebuild Plum Arcade, install `fonttools==4.60.2` in a Python environment and run `python3 scripts/game_font.py` from the repository root. Keep the filename in `iosApp/Info.plist` and the PostScript name in `theme.cj` in sync with the generator.
