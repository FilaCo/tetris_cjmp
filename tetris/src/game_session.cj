package tetris

const GRAVITY_INTERVAL_MS = 800
const CLEAR_INTERVAL_MS = 200

/**
 * Owns one game.
 */
public class GameSession {
    /**
     * Creates an empty session. Call newGame to start the game.
     */
    @Frozen
    public init() { this(Tetris<PieceSource>(RandomPieceSource())) }

    /**
     * Current game state, e.g. idle.
     */
    @Frozen
    public prop state: GameState { get() { current } }

    /**
     * Visible rows awaiting compaction, with the top row in bit zero.
     * The mask is preserved while paused and cleared after compaction.
     */
    @Frozen
    public prop clearingRows: UInt32 { get() { tetris.clearingRows } }

    /**
     * Start a new game.
     */
    @Frozen
    public func newGame(): Unit {
        beginPiece(spawned: tetris.start())
    }

    /**
     * Apply an input action to the game state.
     */
    @Frozen
    public func apply(action: GameAction): Unit {
        match (current) {
            case Paused(remaining) =>
                if (let GameAction.Resume <- action) { current = Running(remaining) }
            case Running(remaining) =>
                if (let GameAction.Pause <- action) {
                    current = Paused(remaining)
                } else if (!tetris.hasFullRows) {
                    movePiece(action)
                }
            case _ => ()
        }
    }

    /**
     * Advance the current game phase by elapsed time.
     */
    @Frozen
    public func advance(elapsed: Duration): Unit {
        var left = elapsed
        while (left > Duration.Zero) {
            let remaining = match (current) {
                case Running(time) => time
                case _ => return
            }
            if (left < remaining) {
                current = Running(remaining - left)
                return
            }
            left -= remaining
            if (tetris.hasFullRows) {
                tetris.compact()
                beginPiece(spawned: tetris.spawnNext())
            } else {
                descend()
            }
        }
    }

    /**
     * Fills a 20-row buffer with visible cells, including the active piece.
     * @note: Three bits per cell, least significant cell first: empty, I, O, T, S, Z, J, L.
     */
    @Frozen
    public func snapshot(into: Array<UInt32>): Unit {
        tetris.snapshot(into)
    }

    @Frozen
    init(tetris: Tetris<PieceSource>) {
        this(tetris, GameState.Idle)
    }

    @Frozen
    private GameSession(
        private let tetris: Tetris<PieceSource>,
        private var current: GameState,
    ) {}

    private func movePiece(action: GameAction) {
        match (action) {
            case MoveLeft => tetris.tryMoveLeft()
            case MoveRight => tetris.tryMoveRight()
            case RotateCw => tetris.rotate(clockwise: true)
            case RotateCcw => tetris.rotate(clockwise: false)
            case SoftDrop => descend()
            case HardDrop =>
                tetris.drop()
                lockPiece()
            case _ => ()
        }
        ()
    }

    private func beginPiece(spawned!: Bool) {
        current = if (spawned) { Running(Duration.millisecond * GRAVITY_INTERVAL_MS) } else { GameOver }
    }

    private func descend() {
        if (tetris.tryMoveDown()) {
            current = Running(Duration.millisecond * GRAVITY_INTERVAL_MS)
        } else {
            lockPiece()
        }
    }

    private func lockPiece() {
        tetris.lock()
        if (tetris.hasFullRows) {
            current = Running(Duration.millisecond * CLEAR_INTERVAL_MS)
        } else {
            beginPiece(spawned: tetris.spawnNext())
        }
    }
}

/**
 * State reported by a game session.
 */
public enum GameState {
    /**
     * The session is waiting for its first game.
     */
    | Idle
    /**
     * Game running.
     */
    | Running(/* remaining */Duration)
    /**
     * Game paused.
     */
    | Paused(/* remaining */Duration)
    /**
     * The next piece could not spawn.
     */
    | GameOver
}
