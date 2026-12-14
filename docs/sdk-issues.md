# Cangjie SDK issues

## Frozen delegating constructors

With `cjc 1.3.0-alpha.20261206001009`, a library containing an exported `@Frozen` constructor can compile successfully while a package that imports it at `-O2` fails with `not all the member variables are initialized in this constructor`.

The failure occurs when the imported constructor delegates via `this(...)` to a constructor whose body is unavailable to the importing package. The initialization checker only recognizes delegation when it has the callee's body. [Compiler initialization analysis](https://github.com/cangjielanguage/cangjie_compiler/blob/9a6b63c5a2009cbfef4d218bfc27b7007e93d451/src/CHIR/Analysis/MaybeUninitAnalysis.cpp#L197-L209)

**Workaround.** Mark every constructor in the delegation chain with `@Frozen`. In `GameSession`, this includes the public no-argument constructor, the internal constructor that accepts the game engine, and the private primary constructor that initializes `tetris` and `current`. [GameSession implementation](../tetris/src/game_session.cj)
