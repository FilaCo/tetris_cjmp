package tetris

public class GameSession {
    public init() {
        this(Tetris())
    }

    private GameSession(private let tetris: Tetris) {}

    public func newGame(): Unit {
        tetris.start()
    }

    public func apply(action: GameAction): Unit {}

    public func advance(elapsed: Duration): Unit {}
}
