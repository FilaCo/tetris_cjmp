# 0005 Check collisions one row at a time

Date: 2026-12-11

Status: accepted

## Context

Board rows already store one bit per column. The original collision check visited up to 16 cells for each candidate placement. A four-bit slice of the piece can test an entire row for overlap if its bit order matches the board. [Source masks](0004-tetromino-masks.md)

## Decision

Store a shared board-order mask for each packed piece key, with the top-left cell in bit zero. For each occupied mask row, check its vertical position and whether shifting it into board coordinates would discard an occupied cell. A bitwise AND with the board row then detects overlap. Empty mask rows can extend beyond the board. Placement and snapshots read the same board-order masks. [Implementation](../../tetris/src/common/game/board.cj)

## Consequences

The board reads the 32-entry piece table directly. The benchmark compares both checks on the same 4,096 placements (seed 42), including positions beyond the edges. Masks are looked up before timing. The partially filled board has random occupancy in its bottom half. [Benchmark and equivalence test](../../tetris/src/common/game/board_test.cj)

Median time per 4,096 placements in one optimized host run on arm64 macOS with Cangjie 1.3.0-alpha.20261206001009:

| Board | Cell check | Row check | Speedup |
| --- | ---: | ---: | ---: |
| Empty | 37.97 µs | 16.63 µs | 2.28× |
| Partially filled | 30.97 µs | 15.67 µs | 1.98× |

Reproduce from the repository root with `cjpm bench -m tetris --filter 'BoardTest.fits*'`.
