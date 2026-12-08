package tetris

public struct GameSession {
    public init() {
        this(Tetris())
    }

    private GameSession(private var model: Tetris) {}

    public mut func newGame(): Unit {
        model.start()
    }

    public mut func apply(action: GameAction): Unit {}

    public mut func advance(elapsed: Duration): Unit {}
}
