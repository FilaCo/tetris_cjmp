# 0006 Expose packed cell codes through GameSession

Date: 2026-12-11

Status: accepted

## Context

The occupancy masks in [ADR 0002](0002-game-session-api.md) identify filled cells. Drawing each piece in its own colour and highlighting completed rows also requires the piece kind and the rows awaiting compaction.

## Decision

Keep `GameSession` as the platform API. Platforms submit `GameAction` values and reuse a buffer of 20 `UInt32` rows for snapshots of the board and active piece. Rows run from top to bottom. Each row packs ten three-bit cells with the leftmost cell in the least significant bits. Codes 0 through 7 mean empty, I, O, T, S, Z, J and L.

The session exposes its phase through `state`. During the 200 ms clearing interval, `clearingRows` marks full visible rows, with bit zero at the top. Pausing preserves the mask until play resumes and compaction completes.

## Consequences

Renderers must migrate their snapshot buffers and compare cell codes to detect colour changes. A highlight transition invalidates the whole row. The board also stores packed codes internally. Its [row collision check](0005-row-collision-checks.md) expands each occupied piece cell to three set bits before testing for overlap with any kind. The timings recorded in ADR 0005 describe the earlier one-bit board.
