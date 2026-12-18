# Cangjie Native FFI demo for iOS and Android

This Tetris prototype shows how iOS and Android apps can use the same game logic through Cangjie's Native FFI (foreign function interface). The [shared Cangjie module](tetris/) defines the board, the pieces, and the `GameSession` API.

## Objective-C interop on iOS

The [SwiftUI screen](iosApp/tetris/tetrisApp.swift) embeds [TetrisUIView](tetris/src/ios/tetris_ui_view.cj), a UIKit view written in Cangjie. The `@ObjC` annotation makes the view available to Swift through Objective-C interop.

## Java interop on Android

[MainActivity](androidApp/app/src/main/java/dev/filaco/tetris/MainActivity.kt) embeds the Cangjie [TetrisView](tetris/src/android/tetris_view.cj) with Compose `AndroidView`. The view extends Android’s `FrameLayout` directly. [The build script](tetris/scripts/android-bindings.sh) runs `java-mirror-gen` on `android.jar` to expose widgets, touch events and Canvas drawing to Cangjie.

See [Android frame measurements](docs/android-performance.md) for the drag scenario and gesture settings.
