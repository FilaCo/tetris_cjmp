# Conventions

| # | Rule |
| --- | --- |
| C1 | Keep unit tests in `*_test.cj` files beside the code they exercise. |
| C2 | Mark the three phases of each test with `// arrange`, `// act`, and `// assert` comments. |
| C3 | Implement microbenchmarks with `@Bench`. |
| C4 | Use the full capabilities of `std.unittest`, `std.unittest.testmacro`, and `std.unittest.mock`. Prefer parameterized tests for cases that differ only in their inputs and expected results. Write property-based tests for invariants and use mocks to test interactions with dependencies. |
| C5 | Design classes for testability. For example, a test should be able to set up a nearly full row, place the missing piece, and verify that the row clears through the board’s public API. |
| C6 | Prefer declare fields within primary constructors where possible. |
| C7 | Avoid magic constants. Give values with domain meaning a descriptive name. When an inline literal is easier to read, choose the notation that best conveys its meaning. For example, in a tetromino rotation table, the T mask `0b0100_1110_0000_0000` shows one board cell per bit and one row per group of four bits. |
| C8 | Use multiline `/** ... */` blocks for comments on top-level declarations and their members. Put each delimiter on its own line and prefix each line of text with ` * `, even for a single sentence. Inside function, constructor, and accessor bodies, use `//` on each comment line. Reserve inline `/* ... */` for comments between tokens where whitespace is valid, as in `let val: Type/* <Type> */ = ...`. |
| C9 | Give each declaration the narrowest visibility its callers require. |
| C10 | Mark Cangjie functions with `@Frozen` when doing so improves performance. This project does not require binary compatibility. |
| C11 | Mark functions with `const` whenever Cangjie permits it. Use `const` instead of `let` for top-level values whenever they qualify as compile-time constants. |
| C12 | Write explicit types for `public` declarations, including function parameters and return types. Elsewhere, omit type annotations unless the compiler needs them to infer the intended type. |
| C13 | When a Cangjie parameter accepts an implementation of an interface `I`, prefer a type parameter `T` constrained by `where T <: I`. If the implementation is stored, use `T` for the field as well. |
| C14 | Keep all comments concise. Implementation comments explain the reason for a decision or the purpose it serves. Give every exported declaration a comment. It may describe what the declaration does and, when useful to callers, why they would use it. |
