package tetris_ios

import objc.lang.*
import tetris.{GameAction, GameSession}
import tetris_ios.foundation.NSObject

@ObjC["GameSession"]
public class OCGameSession <: NSObject {
    private var inner: GameSession

    public init() {
        inner = GameSession()
    }

    public func newGame(): Unit {
        inner.newGame()
    }

    public func apply(action: UInt8): Unit {
        inner.apply(decodeAction(action))
    }

    public func advance(elapsedMs: Float64): Unit {
        inner.advance(Duration.millisecond * elapsedMs)
    }
}

private func decodeAction(raw: UInt8): GameAction {
    match (raw) {
        case 0 => MoveLeft
        case 1 => MoveRight
        case 2 => RotateCw
        case 3 => SoftDrop
        case 4 => HardDrop
        case 5 => Pause
        case 6 => Resume
        case _ => throw IllegalArgumentException("expected action <= 6, got: ${raw}")
    }
}
