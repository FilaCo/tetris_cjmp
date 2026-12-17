# 0009 Test common code without a native product

Date: 2026-12-17

Status: accepted

## Context

[ADR 0008](0008-single-module.md) put the game and UI in one module. Its drawing adapters required separate host products and two test runs. Both adapters can use the same rectangle and tile callbacks.

## Decision

Keep one module with shared code and tests in `common` and two native products, `ios` and `android`. Inject drawing callbacks into `BoardCanvas`. Exercise exported views from their native hosts.

## Consequences

The host manifest declares only `common`. Adding the mobile products during host testing would make CJPM look for an OS-specific product. Mobile builds append both products and select one by target. The manifest remains shared, so run builds sequentially.
