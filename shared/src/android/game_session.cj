features {os.android}
package shared

import java.lang.JObject

@Java["dev.filaco.tetris.GameSession"]
public class JGameSession <: JObject {
    public init() {
        this(GameSession())
    }
    private JGameSession(private let inner: GameSession) {}

    public func newGame(): Unit {
        inner.newGame()
    }

    public func apply(action: Int8): Unit {
        inner.apply(GameAction.from(action))
    }

    public func advance(elapsedMs: Float32): Unit {
        inner.apply(Duration.milliseconds(elapsedMs))
    }
}

private static const GAME_ACTIONS =
    [MoveLeft, MoveRight, RotateCw, SoftDrop, HardDrop, Pause, Resume]

extend GameAction {
    static func from(raw: Int8): GameAction {
        GAME_ACTIONS[raw]
    }
}
