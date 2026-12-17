# 0008 Build the game and UI in one module

Date: 2026-12-16

Status: superseded by [ADR 0009](0009-common-tests.md)

## Context

The compiler rejects Objective-C exports marked `common` or `specific`. [ADR 0007](0007-ui-source-sets.md) showed how to keep exported views in the iOS source set. That also allows the rules and UI to share a package.

## Decision

Use one `tetris` module. Put game logic, `GameSession` and shared UI in `src/common`. Select the Apple drawing adapter with `user.tetris.apple` and the Android adapter with `os.android`. Keep exported UIKit views as ordinary classes in `src/ios`.

## Consequences

Each mobile build produces one library containing the rules and UI. The UI continues to access game state through `GameSession`. CJPM runs tests from the selected product, so the macOS product includes the core tests and benchmarks. The [workspace hook](../architecture.md#building-the-ui) still generates one manifest per build. Run builds for different targets sequentially.
