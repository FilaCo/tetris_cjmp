# Cangjie Native FFI demo for iOS and Android

This Tetris prototype shows how iOS and Android apps can use the same game logic through Cangjie's Native FFI (foreign function interface). The [shared Cangjie module](tetris/) defines the board, the pieces, and the `GameSession` API.

The [gameplay roadmap](docs/roadmap.md) tracks remaining differences from the Tetris Guideline and optional game modes.

## Objective-C interop on iOS

The [SwiftUI screen](iosApp/tetris/tetrisApp.swift) embeds [TetrisUIView](tetris/src/ios/tetris_ui_view.cj), a UIKit view written in Cangjie. The `@ObjC` annotation makes the view available to Swift through Objective-C interop.

## Java interop on Android

[MainActivity](androidApp/app/src/main/java/dev/filaco/tetris/MainActivity.kt) embeds the Cangjie [GameView](tetris/src/android/game_view.cj) with Compose `AndroidView`. The view extends Android’s `FrameLayout` directly. [The build script](tetris/scripts/android-bindings.sh) runs `java-mirror-gen` on `android.jar` to expose widgets, touch events and Canvas drawing to Cangjie.

On Apple silicon, install Android SDK Platform 37.0 and NDK 30.0.16248370 in Android Studio. Extract the Cangjie 1.3 Android SDK into `~/.cangjie_android` or set `CANGJIE_ANDROID_HOME` to its root. Gradle also accepts `-PcangjieHome=/path/to/sdk`. The iOS SDK can stay in `~/.cangjie`.

Open `androidApp` in Android Studio and run the app on an arm64 device or emulator (API 24 or later). To build and test from a shell with the Android Studio JDK active, run the following commands.

```sh
cd androidApp
./gradlew :app:assembleDebug :app:assembleRelease
./gradlew :app:connectedDebugAndroidTest
```
