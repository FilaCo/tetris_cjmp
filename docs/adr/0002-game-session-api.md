# 0002 Access the core through GameSession

Date: 2026-12-10

Status: superseded by [ADR 0006](0006-packed-session-snapshots.md)

## Context

Both platform modules need to start a game and submit player actions. The renderer needs occupied cells, while the engine also tracks hidden rows and the active piece.

## Decision

Expose `GameSession` as the core API. Platform code translates input into `GameAction`. The core applies the rules and fills a caller-owned buffer on `snapshot`, combining the board and active piece into 20 visible row masks. [Session API](../../tetris/src/common/game/game_session.cj)

## Consequences

The renderer can reuse its buffers across updates. The engine can change how it stores pieces while preserving the snapshot contract. The iOS view already uses this path. [iOS consumer](../../tetris/src/ios/tetris_ui_view.cj)
