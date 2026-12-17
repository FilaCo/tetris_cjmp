# Conventions

| # | Rule |
| --- | --- |
| C1 | Keep Cangjie unit tests and benchmarks next to the code in `src/common/` in `*_test.cj` files. Inject callbacks or test doubles for native dependencies. Test Java and Objective-C exports in Kotlin and Swift respectively. |
| C2 | Mark the three phases of each test with `// arrange`, `// act`, and `// assert` comments. |
| C3 | Implement microbenchmarks with `@Bench`. |
| C4 | Use the full capabilities of `std.unittest` and `std.unittest.testmacro`. Prefer parameterized tests for cases that differ only in their inputs and expected results. Write property-based tests for invariants and use test doubles to check interactions with dependencies. |
| C5 | Design classes for testability. For example, a test should be able to set up a nearly full row, place the missing piece, and verify that the row clears through the board’s public API. |
| C6 | Prefer declare fields within primary constructors where possible. |
| C7 | Avoid magic constants. Give values with domain meaning a descriptive name. When an inline literal is easier to read, choose the notation that best conveys its meaning. For example, in a tetromino rotation table, the T mask `0b0100_1110_0000_0000` shows one board cell per bit and one row per group of four bits. |
| C8 | Use multiline `/** ... */` blocks for comments on top-level declarations and their members. Put each delimiter on its own line and prefix each line of text with ` * `, even for a single sentence. Inside function, constructor, and accessor bodies, use `//` on each comment line. Reserve inline `/* ... */` for comments between tokens where whitespace is valid, as in `let val: Type/* <Type> */ = ...`. |
| C9 | Give each declaration the narrowest visibility its callers require. |
| C10 | Mark Cangjie functions with `@Frozen` when doing so improves performance. This project does not require binary compatibility. See the [SDK issue with delegating constructors](sdk-issues.md#frozen-delegating-constructors). |
| C11 | Mark functions with `const` whenever Cangjie permits it. Use `const` instead of `let` for top-level values whenever they qualify as compile-time constants. |
| C12 | Write explicit types for `public` declarations, including function parameters and return types. Elsewhere, omit type annotations unless the compiler needs them to infer the intended type. |
| C13 | When a Cangjie parameter accepts an implementation of an interface `I`, prefer a type parameter `T` constrained by `where T <: I`. If the implementation is stored, use `T` for the field as well. |
| C14 | Keep all comments concise. Implementation comments explain the reason for a decision or the purpose it serves. Give every exported declaration a comment. It may describe what the declaration does and, when useful to callers, why they would use it. |
| C15 | Always write `for` loops across multiple lines. Put the loop body on its own line, even when it contains a single statement. |
| C16 | A one-line `if` is appropriate when the condition and its action are both short and reading them together makes the control flow easier to follow. A simple early return is a typical example. |
| C17 | Group declarations by effective visibility first. Follow the [declaration order](#declaration-order) below. |
| C18 | In Cangjie, declare Boolean parameters that select behavior as named parameters so the choice is clear at the call site. For example, declare `rotate(clockwise!: Bool)` and call it as `tetris.rotate(clockwise: false)`. |
| C19 | When comparing two values, put the expected value first and the actual value second in `@Assert(expected, actual)` and `@Expect(expected, actual)`. |
| C20 | Use a blank line between logical steps in a function. Apply the same grouping to top-level declarations and type members. Keep closely related declarations together and use a blank line between groups when it makes their different purposes easier to see. |
| C21 | Use `@Expect` for independent checks so one run reports every mismatch, for example when checking several board rows after compaction. Use `@Assert` for prerequisites that later steps depend on. Use `@PowerAssert` when a failure should stop the test and seeing the intermediate values of a compound expression helps explain the failure. |

## Declaration order

Within a type, apply each rule inside the group formed by the preceding rule.

1. Group members by visibility in the order `public`, `protected`, `internal`, `private`. Count implicit visibility the same as explicit visibility. In Swift, place `open` before `public`, `package` before `internal`, and `fileprivate` before `private`.
2. Within each visibility group, put nested types and type aliases first, then static or class members, then instance members. Treat a Kotlin companion object as one block and apply the same ordering inside it.
3. Within each member group, put constants and stored fields or properties first, followed by constructors, computed properties and subscripts, then functions and operators. Use the property's read visibility when its setter has narrower access.
4. Keep overloads together within their group. Use domain or usage order to break ties. For example, put the operation that starts a session before the operations that advance it.

In a file, keep the language header and imports first, then group top-level declarations by the same visibility order. Within each group, place constants and stored values first, then types and type aliases, then computed properties and functions. Place extensions after the type they extend when both appear in the same file.

Language constraints and behavior take precedence. In Cangjie, place a top-level value before the first declaration in the same file that reads it. Keep fields declared by a primary constructor in its parameter list (C6), preserve initialization order across stored values and initializer blocks, and keep enum cases in their declared order.
