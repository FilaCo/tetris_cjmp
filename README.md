# Cangjie Native FFI demo for iOS and Android

This Tetris prototype shows how iOS and Android apps can use the same game logic through Cangjie's Native FFI (foreign function interface). The [shared Cangjie module](tetris/) defines the board, the pieces, and the `GameSession` API.

The [gameplay roadmap](docs/roadmap.md) tracks remaining differences from the Tetris Guideline and optional game modes.

## Objective-C interop on iOS

The [SwiftUI screen](iosApp/tetris/tetrisApp.swift) embeds [TetrisUIView](tetris_ios/src/tetris_ui_view.cj), a UIKit view written in Cangjie. The `@ObjC` annotation makes the view available to Swift through Objective-C interop.
