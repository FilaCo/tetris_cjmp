features {os.android}
package shared

import java.lang.*

@Java["java.dev.filaco.tetris.GameSession"]
public class JGameSession <: JObject {
    private let inner: GameSession

    public init() {
        inner = GameSession()
    }

    public func newGame(): Unit {
        inner.newGame()
    }

    public func apply(action: Int8): Unit {
        inner.apply(GameAction.from(action))
    }

    public func advance(elapsedMs: Float64): Unit {
        inner.advance(Duration.millisecond * elapsedMs)
    }
}

extend GameAction {
    static func from(raw: Int8): GameAction {
        match (raw) {
            case 0 => MoveLeft
            case 1 => MoveRight
            case 2 => RotateCw
            case 3 => SoftDrop
            case 4 => HardDrop
            case 5 => Pause
            case 6 => Resume
            case _ => throw IllegalArgumentException("expected 0 <= action <= 6, got: ${raw}")
        }
    }
}
