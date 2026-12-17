# 0003 Export a self-contained native game view

Date: 2026-12-10

Status: accepted

## Context

The native application needs a component it can place on a screen. Exposing a session alone leaves the host responsible for interpreting touches, requesting board data, and scheduling redraws.

## Decision

Expose the game surface as a platform-native view. The view owns a session and handles input and drawing. iOS exports a `UIView` subclass to Swift through `TetrisKit`. Android exports a subclass of `android.view.View` to Java and Kotlin. Compose hosts it with `AndroidView`. [iOS view](../../tetris/src/ios/tetris_ui_view.cj) · [Android view interoperability](https://developer.android.com/develop/ui/compose/migrate/interoperability-apis/views-in-compose)

## Consequences

The host creates and embeds one view. Movement commands and board snapshots stay on the Cangjie side of the host API. Each platform module supplies its own touch and drawing code. [Android view](../../tetris/src/android/java/game_view.cj)
