# 0007 Build native bindings from one UI package

Date: 2026-12-15

Status: superseded by [ADR 0008](0008-single-module.md)

## Context

[ADR 0001](0001-core-and-platform-modules.md) separates the platform packages because the compiler rejects exported Objective-C classes declared as `common` or `specific`. Ordinary exported classes can use a `specific` implementation in the same package.

## Decision

Keep the rules and session in `tetris`. Use one `tetris_ui` package for shared UI and native bindings. Define the drawing contract on `common class BoardCanvas`. Map `os.ios` and `os.darwin` to `user.tetris_ui.apple` so UIKit views and macOS tests share the same drawing implementation. Declare exported views as ordinary classes in the iOS product. Select the Android implementation with `os.android`.

## Consequences

The [mobile build](../architecture.md#building-the-ui) selects a static archive for iOS and a dynamic library for Android. The workspace hook rewrites the UI manifest for each target. Concurrent builds in one checkout can overwrite each other’s settings. Host tests exercise both drawing adapters without loading UIKit or Java. Native app builds still need separate verification.
