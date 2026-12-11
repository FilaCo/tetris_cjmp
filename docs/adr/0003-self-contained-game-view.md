# 0003 Export a self-contained native game view

Date: 2026-12-10

Status: accepted

## Context

The native application needs a component it can place on a screen. Exposing a session alone leaves the host responsible for interpreting touches, requesting board data, and scheduling redraws.

## Decision

Expose the game surface as a platform-native view. The view owns a session and handles input and drawing. iOS exports a `UIView` subclass to Swift through `TetrisKit`. Android will export a subclass of `android.view.View` to Java and Kotlin. Compose can host it with `AndroidView`. [iOS view](../../tetris_ios/src/tetris_ui_view.cj) · [Android view interoperability](https://developer.android.com/develop/ui/compose/migrate/interoperability-apis/views-in-compose)

## Consequences

The host creates and embeds one view. Movement commands and board snapshots stay on the Cangjie side of the host API. Each platform module supplies its own touch and drawing code. Android currently exports a session wrapper; implementing the Android view is pending. [Android wrapper](../../tetris_android/src/game_session.cj)
