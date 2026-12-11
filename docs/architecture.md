# Module architecture

The project has one shared game core and a platform module for each native app. Dependencies point toward the core.

```mermaid
flowchart LR
    ios["Native app · iosApp"] -->|TetrisKit| iosModule["Platform module · tetris_ios"]
    android["Native app · androidApp"] -->|tetris_cj| androidModule["Platform module · tetris_android"]
    iosModule -->|GameSession| core["Core · tetris"]
    androidModule -->|GameSession| core
```

## Responsibilities

| Role | Modules | Responsibility |
| --- | --- | --- |
| Core | [tetris](../tetris/) | Owns the board, pieces, and game rules. Exposes `GameSession` so both platforms can apply actions and read the visible board using the same game model. |
| Platform module | [tetris_ios](../tetris_ios/), [tetris_android](../tetris_android/) | Connects the core to one platform. Owns the bindings, translates platform input into core calls, and exposes an interface the native app can use, such as a view or a session wrapper. |
| Native app | [iosApp](../iosApp/), [androidApp](../androidApp/) | Owns the application entry point, screen composition, and packaging. Includes its platform module in the app build. |

## How the modules interact

The boundary between a platform module and the core is `GameSession`. The platform module creates a session and calls `newGame()` to start it. When input arrives, the module translates it into a `GameAction` and calls `apply`. The core decides whether the action changes the game state. For example, the platform interprets a drag as a request to move left, while the core checks whether the piece fits at the new position. [Session API](../tetris/src/game_session.cj) · [Game rules](../tetris/src/tetris.cj)

To display the result, the platform module can call `snapshot` with a reusable buffer. The core fills it with the visible board, including the active piece. The caller can then draw the occupied cells using platform coordinates and drawing APIs.

The interface between the native app and its platform module varies by platform.

- **iOS** exposes a game view through `TetrisKit`. The app embeds the view in its screen. The view owns the session, handles gestures, and draws board snapshots. [Game view](../tetris_ios/src/tetris_ui_view.cj) · [App screen](../iosApp/tetris/tetrisApp.swift)
- **Android** exposes a session wrapper through the `tetris_cj` library. The wrapper forwards commands to the core. The platform module will also export a subclass of `android.view.View` that owns input and drawing. The Compose screen will host it through `AndroidView`. The current screen displays a greeting. [Session wrapper](../tetris_android/src/game_session.cj) · [App screen](../androidApp/app/src/main/java/dev/filaco/tetris/MainActivity.kt)
