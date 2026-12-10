package tetris

public class GameSession {
    public init() {
        this(Tetris())
    }

    private GameSession(private let tetris: Tetris) {}

    public func newGame(): Unit {
        tetris.start()
    }

    public func apply(action: GameAction): Unit {
        match (action) {
            case MoveLeft => tetris.tryMoveLeft()
            case MoveRight => tetris.tryMoveRight()
            case _ => ()
        }
    }

    public func advance(elapsed: Duration): Unit {}

    public func snapshot(into: Array<UInt16>): Unit {
        tetris.snapshot(into)
    }
}
