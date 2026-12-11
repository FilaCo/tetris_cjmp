package tetris

/**
 * Owns one game.
 */
public class GameSession {
    private let tetris = Tetris(RandomPieceSource())

    /**
     * Creates an empty session. Call newGame to draw the first piece.
     */
    @Frozen
    public init() {}

    /**
     * Start a new game.
     */
    @Frozen
    public func newGame(): Unit {
        tetris.start()
    }

    /**
     * Apply an input action to the game state.
     */
    @Frozen
    public func apply(action: GameAction): Unit {
        match (action) {
            case MoveLeft => tetris.tryMoveLeft()
            case MoveRight => tetris.tryMoveRight()
            case _ => ()
        }
    }

    /**
     * TBD
     */
    @Frozen
    public func advance(elapsed: Duration): Unit {}

    /**
     * Fills a 20-row buffer with visible cells, including the active piece.
     * @note: Bit zero is the leftmost column.
     */
    @Frozen
    public func snapshot(into: Array<UInt16>): Unit {
        tetris.snapshot(into)
    }
}
