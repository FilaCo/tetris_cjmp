# 0010 Compose native views through specific classes

Date: 2026-12-18

Status: proposed

## Context

Both native screens interpret the same board, score and preview changes. The compiler rejects Objective-C exports on `common` and `specific` classes. The host configuration in [ADR 0009](0009-common-tests.md) has no product to supply implementations for common declarations.

## Decision

Try three common classes in [GameDisplay](../../tetris/src/common/game_display.cj). Each product supplies a `HudView`, a `BoardView` and one `PreviewView` per preview. Each native screen constructs a `GameHUD`, which creates one `HudView` from its board, score label and preview controls. The common display receives the initialized adapter and passes it to the child adapters. The common display decides which views to update and builds accessibility labels. Keep native menus, timers and event handling in the screen for this experiment.

## Consequences

The native exports stay independent of the common declarations. Passing the controls directly avoids exposing a partially initialized `GameHUD` or retaining it through the adapter. CJMP requires a common constructor and rejects the `specific` modifier on primary constructors. A private copy constructor satisfies that requirement without exposing native types. Normal construction uses the platform primary constructor. Host implementations record updates for tests. CJPM collects tests from the selected product, so the build hook stages the common tests with the host feature. This adds a generated source directory and test failures can refer to the staged copies.
