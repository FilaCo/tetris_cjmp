# Module architecture

Both native apps build one Cangjie module. The [game package](../tetris/src/common/game/) owns the rules and session. The [shared UI](../tetris/src/common/ui/) imports game types for gestures, layout and drawing. Keep dependencies pointing from `tetris.ui` to `tetris.game`. The [Darwin tests](../tetris/src/darwin/) mirror these packages.

```mermaid
flowchart LR
    ios["iosApp"] -->|TetrisKit| ui["tetris"]
    android["androidApp"] -->|tetris_cj| ui
```

CJPM maps subdirectories to packages. Each selected product needs a package header even when its implementation comes entirely from shared sources. Each header file takes its name from its directory, as in `darwin/darwin.cj` and `ios/game/game.cj`.

## Building the UI

Xcode and Gradle run `cjpm build -m tetris --target <triple>` from the workspace root. The [workspace hook](../build.cj) generates `tetris/cjpm.toml` from the [base template](../tetris/cjpm.toml.in) and adds [mobile settings](../tetris/mobile.toml.in) for native builds. It generates bindings in the selected source set. Host builds and tests use the base template alone. The generated manifest is shared, so simultaneous builds can overwrite each other's settings.

| Target | Source set | Native build |
| --- | --- | --- |
| iOS device and simulator | [ios](../tetris/src/ios/) | Compiles native views with generated Foundation bindings. Xcode links the bundled static archive into TetrisKit. |
| Android arm64 | [android](../tetris/src/android/) | Adds generated Java bindings. Debug and Release share one Gradle task that builds `libtetris.so`. The app packages the runtime and standard library dependencies as shared libraries. |

The [module template](../tetris/cjpm.toml.in) maps both `os.ios` and `os.darwin` to `user.tetris.apple`. The intermediate [Apple source set](../tetris/src/apple/) contains the drawing adapter. Both platforms use the [menu state](../tetris/src/common/ui/menu_state.cj) and [settings](../tetris/src/common/ui/game_settings.cj) from the common source set. CJPM selects `os.ios` from the Xcode target and `os.darwin` for [host tests on macOS](../tetris/src/darwin/). This lets the tests exercise the Apple adapter without loading UIKit.

## How the modules interact

The UI uses `GameSession` to access the core. The view creates a session and calls `newGame()` to start it. When input arrives, the UI translates it into a `GameAction` and calls `apply`. The core decides whether the action changes the game state. For example, the platform interprets a drag as a request to move left, while the core checks whether the piece fits at the new position. [Session API](../tetris/src/common/game/game_session.cj) · [Game rules](../tetris/src/common/game/tetris.cj)

The iOS screen starts in the main menu. The board sends `Pause` when its scene becomes inactive or the player taps pause. Returning to the scene leaves the game paused until the player taps Resume. It passes monotonic timestamps to `tick` before applying input and when a timer fires. The session accounts for elapsed time and exposes `nextStep`, the delay for the next one-shot timer. Only a running session has a pending step. Both views reschedule when a drop or a clock step can change the deadline. Moves and turns keep the existing timer.

To display the result, the UI can call `snapshot` with a reusable buffer. The core fills it with the visible board, including the active piece. The shared [drawBoard](../tetris/src/common/ui/board_drawing.cj) walks the grid, skyline and visible rows. It skips empty cells and clips drawing requests to the dirty region. The native view paints the background and clips to its bounds.

For `os.android`, the workspace hook selects [Java interop](../tetris/src/android/java/) for Android builds and [host tests](../tetris/src/android/test/) on macOS. Both use the [drawing adapter](../tetris/src/android/core/) through `user.tetris.android`.

CJPM selects a `specific` implementation of the `common` class `BoardCanvas`. [iOS](../tetris/src/apple/ui/canvas.cj) forwards rectangles in points for conversion to `CGRect`. [Android](../tetris/src/android/core/ui/canvas.cj) converts pixel rectangles to four Float32 edges for Canvas. Gesture distances use points or dp, so an Android view must divide touch coordinates and cell size by the display density. The [module decision](adr/0008-single-module.md) explains why exported views use ordinary platform declarations.

## Native integration

- **iOS** exposes a game view through `TetrisKit`. The app embeds the view in its screen. The root `TetrisUIView` hosts `GameHUD` and `GameMenu`. Both use `GameButton` controls. The HUD contains `GameBoardView` and three `PiecePreview` views. The board owns the session, handles gestures, and draws board snapshots. The HUD reads the score and three upcoming masks from that same session. [Game view](../tetris/src/ios/tetris_ui_view.cj) · [App screen](../iosApp/tetris/tetrisApp.swift)
- **Android** packages the UI through the `tetris_cj` library. The [board renderer](../tetris/src/android/core/ui/board_renderer.cj) accepts drawing callbacks and a session. Compose hosts [GameView](../tetris/src/android/java/game_view.cj) through `AndroidView`. The Cangjie view owns the session and schedules each step with `View.postDelayed` and a Cangjie implementation of `Runnable`. [Java Mirror Gen](../tetris/scripts/android-bindings.sh) generates the Android API bindings from `android.jar`. The view pauses on loss of window focus and saves gesture preferences in SharedPreferences. [App screen](../androidApp/app/src/main/java/dev/filaco/tetris/MainActivity.kt) · [Native view decision](adr/0003-self-contained-game-view.md)

## Linking UIKit views

`TetrisKit` is a static framework. Compile each generated Objective-C implementation into the framework and keep `-ObjC` on the application target in both configurations. Swift directly references only `TetrisUIView`. Cangjie looks up internal UIKit subclasses by name, so the linker can otherwise omit their Objective-C implementations even when the corresponding Cangjie functions are present. To diagnose a crash in `super.init`, check the final app executable with `nm` for the corresponding class symbol, such as `_OBJC_CLASS_$_GameButton`.
