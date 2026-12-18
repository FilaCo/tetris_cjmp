# Cangjie SDK issues

## ObjCBlock callbacks after garbage collection

With `cjc 1.3.0-alpha.20261206001009`, an Objective-C copy of a block can outlive its Cangjie wrapper. Invoking the copy after GC can crash in `objc.internal.Registry.get`. On iOS this happened when the scene deactivated.

**Workaround.** Keep the original `ObjCBlock` in the view until the observer is removed, the timer is invalidated or the button action is detached. The animation closure runs synchronously when UIKit sets up the animation.

**Removal.** Run `git grep -n KeepAlive -- tetris/src/ios`. Delete the three fields, their comments and all six assignments. Keep the local `block` variables and the normal UIKit cleanup.

**Regression check.** With the candidate SDK and the workaround removed, force GC after registering each callback and allow time for finalizers. Tap Play, wait for the piece to fall, then background the app and return. Check that the pause menu appears and Resume works. Repeat after detaching and reattaching the view.

## Frozen delegating constructors

With `cjc 1.3.0-alpha.20261206001009`, a library containing an exported `@Frozen` constructor can compile successfully while a package that imports it at `-O2` fails with `not all the member variables are initialized in this constructor`.

The failure occurs when the imported constructor delegates via `this(...)` to a constructor whose body is unavailable to the importing package. The initialization checker only recognizes delegation when it has the callee's body. [Compiler initialization analysis](https://github.com/cangjielanguage/cangjie_compiler/blob/9a6b63c5a2009cbfef4d218bfc27b7007e93d451/src/CHIR/Analysis/MaybeUninitAnalysis.cpp#L197-L209)

**Workaround.** Mark every constructor in the delegation chain with `@Frozen`. In `GameSession`, this includes the public no-argument constructor, the internal constructor that accepts the game engine, and the private primary constructor that initializes `tetris` and `current`. [GameSession implementation](../tetris/src/common/game/game_session.cj)

## Common and specific source sets

On Cangjie 1.3.0-alpha.20261206001009 CJPM validates `output-type` before expanding environment variables. The [workspace hook](../build.cj) sets the output type and combined library format before CJPM reads the member manifest.

In [CJPM 1.3.0-alpha.12](https://github.com/cangjielanguage/cangjie_tools/blob/967ee19f23d0f8ae3fbf8cd3098a9bdcada95198/cjpm/src/implement/dep_model.cj#L288-L305), only standalone builds check `combine-all-deps`. For [iOS module LTO](https://github.com/cangjielanguage/cangjie_tools/blob/967ee19f23d0f8ae3fbf8cd3098a9bdcada95198/cjpm/src/implement/lto_combine_mode.cj#L191-L225), CJPM appends `--dy-std` after `--static-std` even when the workspace sets `override-compile-option`. The workspace hook passes standard library bitcode explicitly. The combined archive includes the game logic and UI.

Mock instrumentation produced duplicate export IDs when host tests selected several source sets. The [host product](adr/0010-specific-views.md) stages tests with the current OS feature so CJPM discovers them. The tests inject a `PieceSource` or recording drawing callbacks.

The compiler rejects `const` constructors for `PieceKind` and `ActivePiece` when loading the common source set. It also fails to resolve range iterators inside the generic game class. The constructors use runtime initialization and the game stores a `PieceSource` directly.

Calls to frozen `cellAt` and `std.math.abs` in the common source set produced duplicate definitions when linking the iOS Simulator archive. Keep `cellAt` unfrozen and use the local [gesture magnitude helpers](../tetris/src/common/ui/board_gesture.cj) until the SDK handles these imports. Verify any change by linking the final app.
