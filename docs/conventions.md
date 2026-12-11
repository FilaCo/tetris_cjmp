# Conventions

| # | Rule |
| --- | --- |
| C1 | Keep unit tests in `*_test.cj` files beside the code they exercise. |
| C2 | Mark the three phases of each test with `// arrange`, `// act`, and `// assert` comments. |
| C3 | Implement microbenchmarks with `@Bench`. |
| C4 | Use the full capabilities of `std.unittest`, `std.unittest.macro`, and `std.unittest.mock`. Prefer parameterized tests for cases that differ only in their inputs and expected results. Write property-based tests for invariants and use mocks to test interactions with dependencies. |
| C5 | Design classes for testability. For example, a test should be able to set up a nearly full row, place the missing piece, and verify that the row clears through the board’s public API. |
