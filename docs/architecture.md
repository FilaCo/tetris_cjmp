# Module architecture

The project has one shared game core and a platform module for each native app. Dependencies point toward the core.

```mermaid
flowchart LR
    ios["Native app · iosApp"] -->|TetrisKit| iosModule["Platform module · tetris_ios"]
    android["Native app · androidApp"] -->|tetris_cj| androidModule["Platform module · tetris_android"]
    iosModule -->|GameSession| core["Core · tetris"]
    androidModule -.->|planned GameSession integration| core
```

## Responsibilities

| Role | Modules | Responsibility |
| --- | --- | --- |
| Core | [tetris](../tetris/) | Owns the board, pieces, and game rules. Exposes `GameSession` so both platforms can apply actions and read the visible board using the same game model. |
| Platform module | [tetris_ios](../tetris_ios/), [tetris_android](../tetris_android/) | Connects the core to one platform. Owns the bindings, translates platform input into core calls, and exposes a native game view for the app to embed. |
| Native app | [iosApp](../iosApp/), [androidApp](../androidApp/) | Owns the application entry point, screen composition, and packaging. Includes its platform module in the app build. |

## How the modules interact

The boundary between a platform module and the core is `GameSession`. The platform module creates a session and calls `newGame()` to start it. When input arrives, the module translates it into a `GameAction` and calls `apply`. The core decides whether the action changes the game state. For example, the platform interprets a drag as a request to move left, while the core checks whether the piece fits at the new position. [Session API](../tetris/src/game_session.cj) · [Game rules](../tetris/src/tetris.cj)

The iOS screen starts in the main menu. The board sends `Pause` when its scene becomes inactive or the player taps pause. Returning to the scene leaves the game paused until the player taps Resume. It passes monotonic timestamps to `tick` before applying input and when a timer fires. The session accounts for elapsed time and exposes `nextStep`, the delay for the next one-shot timer. Only a running session has a pending step. The view reschedules when a drop or a clock step can change the deadline. Moves and turns keep the existing timer.

To display the result, the platform module can call `snapshot` with a reusable buffer. The core fills it with the visible board, including the active piece. The caller can then draw the occupied cells using platform coordinates and drawing APIs.

The interface between the native app and its platform module varies by platform.

- **iOS** exposes a game view through `TetrisKit`. The app embeds the view in its screen. The root `TetrisUIView` hosts `GameHUD` and `GameMenu`. Both use `GameButton` controls. The HUD contains `GameBoardView` and three `PiecePreview` views. The board owns the session, handles gestures, and draws board snapshots. The HUD reads the score and three upcoming masks from that same session. [Game view](../tetris_ios/src/tetris_ui_view.cj) · [App screen](../iosApp/tetris/tetrisApp.swift)
- **Android** packages the platform module through the `tetris_cj` library. The Compose screen currently displays a greeting. The planned game view will handle input and drawing and will be hosted through `AndroidView`. [App screen](../androidApp/app/src/main/java/dev/filaco/tetris/MainActivity.kt) · [Native view decision](adr/0003-self-contained-game-view.md)

## Linking UIKit views

`TetrisKit` is a static framework. Compile each generated Objective-C implementation into the framework and keep `-ObjC` on the application target in both configurations. Swift directly references only `TetrisUIView`. Cangjie looks up internal UIKit subclasses by name, so the linker can otherwise omit their Objective-C implementations even when the corresponding Cangjie functions are present. To diagnose a crash in `super.init`, check the final app executable with `nm` for the corresponding class symbol, such as `_OBJC_CLASS_$_GameButton`.
