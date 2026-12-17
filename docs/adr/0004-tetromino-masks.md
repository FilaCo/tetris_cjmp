# 0004 Store tetromino occupancy masks in a shared array

Date: 2026-12-11

Status: accepted

## Context

Collision checks and snapshots both need the occupied cells of a piece in a given orientation. A 4×4 occupancy mask fits in a UInt16. The original implementation selected a literal mask using a match over the packed piece and rotation byte. An indexed table can express the same mapping in four entries per piece. [Related representations](../prior-art.md)

## Decision

Store the masks in one private Array shared by every session. The index is the packed piece and rotation byte. Empty and invalid keys yield zero. Bit zero represents the top-left cell and each group of four bits represents a row. [Core implementation](../../tetris/src/common/game/piece.cj)

Two optimized host runs (arm64 macOS, Cangjie 1.3.0-alpha.20261206001009) gave the following median times per 4,096 lookups. The ordering of match and Array changed between runs. VArray took longer in both.

| Lookup | First run | Repeat |
| --- | ---: | ---: |
| match | 1.535 µs | 1.907 µs |
| Array | 1.917 µs | 1.854 µs |
| VArray | 2.822 µs | 2.824 µs |

## Consequences

The table groups entries by piece, with one orientation per line. Lookup reads the shared array at runtime. The 32 entries require 64 bytes of element data plus one array’s storage overhead. The fixed-length VArray alternative can store those elements inline. The literal match, Array, and VArray variants are kept in the benchmark suite, with equivalence checks for all byte values. [Lookup benchmarks](../../tetris/src/darwin/game/mask_lookup_test.cj) · [Heap benchmark](../../tetris/src/darwin/game/memory_test.cj).
