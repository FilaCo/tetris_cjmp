# Module architecture

Both native apps build one Cangjie module. The [game package](../tetris/src/common/game/) owns the rules and session. The [shared UI](../tetris/src/common/ui/) imports game types for gestures, layout and drawing. Keep dependencies pointing from `tetris.ui` to `tetris.game`. Unit tests live alongside the code they exercise.

```mermaid
flowchart LR
    ios["iosApp"] -->|TetrisKit| ui["tetris"]
    android["androidApp"] -->|tetris_cj| ui
```

CJPM maps subdirectories to packages. Each selected product needs a package header even when its implementation comes entirely from shared sources. Each header file takes its name from its directory, as in `android/game/game.cj` and `ios/game/game.cj`.

## Building the UI

Xcode and Gradle run `cjpm build -m tetris --target <triple>` from the workspace root. The [workspace hook](../build.cj) passes the event and target to [workspace.sh](../tetris/scripts/workspace.sh), which generates `tetris/cjpm.toml` from the [base template](../tetris/cjpm.toml.in) and adds [mobile settings](../tetris/mobile.toml.in) for native builds. It generates bindings in the selected source set. Host builds append the [host product](../tetris/host.toml.in). The generated manifest is shared, so simultaneous builds can overwrite each other's settings.

| Target | Source set | Native build |
| --- | --- | --- |
| iOS device and simulator | [ios](../tetris/src/ios/) | Compiles native views with generated Foundation bindings. Xcode links the bundled static archive into TetrisKit. |
| Android arm64 | [android](../tetris/src/android/) | Adds generated Java bindings. Debug and Release share one Gradle task that builds `libtetris.so`. The app packages the runtime and standard library dependencies as shared libraries. |

On Linux and macOS the hook stages the [host adapters](../tetris/src/host/) and copies of the common tests under `tetris/target/host` with the current OS feature. Edit the sources under `src` because each build regenerates the staged files. The mobile template adds `os.ios` and `os.android` so CJPM can select the native product for the target. Shared files carry `@NonProduct` for mobile compilation. See [ADR 0010](adr/0010-specific-views.md).

## How the modules interact

Each native screen owns a [GameViewModel](../tetris/src/common/ui/game_view_model.cj). It holds the [session](../tetris/src/common/game/game_session.cj), active gesture, menu state and gesture settings. Native views send menu commands, touch samples and timer callbacks to the model. The model translates input into game actions and selects the next screen. The [game rules](../tetris/src/common/game/tetris.cj) decide whether each move succeeds.

When a menu opens or preferences change, [menuContent](../tetris/src/common/ui/menu_content.cj) supplies the heading, detail, ordered buttons and their actions. UIKit binds each action to a button. [GameMenu](../tetris/src/android/game_menu.cj) maps button IDs to the current list. During play the screen updates the HUD without rebuilding menu content.

[GameLayout](../tetris/src/common/ui/game_layout.cj) fits the board, rim, score, previews and pause button into the available area. UIKit uses points within the safe area. Android converts pixels to dp before layout and scales the resulting rectangles back to pixels for drawing. The platforms share [preview geometry](../tetris/src/common/ui/preview_layout.cj), [title decorations](../tetris/src/common/ui/title_layout.cj), [colors and dimensions](../tetris/src/common/ui/theme.cj) and [tile names](../tetris/src/common/ui/tile_assets.cj). Each platform loads its own images and fonts.

Each call to the view model that changes the display returns a synchronous `ViewUpdate`. A move or turn normally redraws only the board. A drop or elapsed gravity step updates the session display and resets the native one-shot timer using `nextStep`. An early timer callback only reschedules the timer. The model advances the clock before applying a gesture or pausing, so a game that ends during that step shows the result screen. Native views persist preferences when the model reports a settings change.

[GameDisplay](../tetris/src/common/game_display.cj) uses the flags from `ViewState` to request board redraws and send changed scores and previews to native controls. When Java or Objective-C creates the native screen, the screen constructs its `GameHUD`. The HUD creates a single `HudView` from the board, score label and previews. The screen passes `hud.hudView` to `GameDisplay`, so the child adapters reuse the controls attached to that HUD.

To display the result, the UI can call `snapshot` with a reusable buffer. The core fills it with the visible board, including the active piece. The shared [drawBoard](../tetris/src/common/ui/board_drawing.cj) walks the grid, skyline and visible rows. It skips empty cells and clips drawing requests to the dirty region. The native view paints the background and clips to its bounds.

[BoardCanvas](../tetris/src/common/ui/board_drawing.cj) takes two callbacks. UIKit converts the rectangles to points in a `CGRect`. Android uses `pixelCanvas` to obtain four pixel edges. Android divides touch coordinates by display density before gesture recognition. Tests record the same calls without loading either native framework.

## Native integration

- **iOS** exposes a game view through `TetrisKit`. The app embeds the view in its screen. The root `TetrisUIView` hosts `GameHUD` and `GameMenu`. Both use `GameButton` controls. The HUD contains `GameBoardView` and three `PiecePreview` views. The root view owns the view model, schedules NSTimer callbacks and pauses on scene deactivation. The board maintains snapshot buffers and invalidates changed regions. The HUD reads the score and three upcoming masks from that same session. [TetrisUIView](../tetris/src/ios/tetris_ui_view.cj) · [App screen](../iosApp/tetris/tetrisApp.swift)
- **Android** packages the UI through the `tetris_cj` library. The [GameHUD](../tetris/src/android/game_hud.cj) holds a `GameBoardView`, three `PiecePreview` views, text labels and the pause button. A separate menu layer can cover the HUD without replacing it. A move invalidates only the board. The score and previews use the change flags from [ViewState](../tetris/src/common/ui/view_state.cj). Compose hosts [TetrisView](../tetris/src/android/tetris_view.cj) through `AndroidView`. The Cangjie view forwards system Back to the view model and schedules each step with `View.postDelayed` and a Cangjie implementation of `Runnable`. [Java Mirror Gen](../tetris/scripts/android-bindings.sh) generates the Android API bindings from `android.jar`. The view pauses on loss of window focus and saves gesture preferences in SharedPreferences. [App screen](../androidApp/app/src/main/java/dev/filaco/tetris/MainActivity.kt) · [Native view decision](adr/0003-self-contained-game-view.md)

## Linking UIKit views

`TetrisKit` is a static framework. Compile each generated Objective-C implementation into the framework and keep `-ObjC` on the application target in both configurations. Swift directly references only `TetrisUIView`. Cangjie looks up internal UIKit subclasses by name, so the linker can otherwise omit their Objective-C implementations even when the corresponding Cangjie functions are present. To diagnose a crash in `super.init`, check the final app executable with `nm` for the corresponding class symbol, such as `_OBJC_CLASS_$_GameButton`.
