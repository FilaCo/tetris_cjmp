package tetris

import std.time.MonoTime

/**
 * Number of upcoming pieces visible to the player.
 */
public const PREVIEW_COUNT: Int64 = 3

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
    public init() { this(Tetris<PieceSource>(BagPieceSource())) }

    /**
     * Points awarded for completed line clears in this game.
     */
    public prop score: Int64 { get() { points } }

    /**
     * Current game state, e.g. idle.
     */
    @Frozen
    public prop state: GameState { get() { current } }

    /**
     * Last hidden row, including the active piece, packed like a snapshot row.
     */
    @Frozen
    public prop skyline: UInt32 { get() { tetris.skyline } }

    /**
     * Visible rows awaiting compaction, with the top row in bit zero.
     * The mask is preserved while paused and cleared after compaction.
     */
    @Frozen
    public prop clearingRows: UInt32 { get() { tetris.clearingRows } }

    /**
     * Delay until the next board change while the clock is active.
     */
    public prop nextStep: ?Duration {
        get() {
            if (let Running(time) <- current) { return time }
            None
        }
    }

    /**
     * Upcoming colour and 4x4 mask, bit zero at top left, nearest first.
     */
    public func preview(index: Int64): (CellKind, UInt16) { tetris.preview(index) }

    /**
     * Start a new game.
     */
    @Frozen
    public func newGame(now!: MonoTime = MonoTime.now()): Unit {
        points = 0
        lastTick = now
        beginPiece(spawned: tetris.start())
    }

    /**
     * Apply an action, optionally advancing to its timestamp first.
     */
    @Frozen
    public func apply(action: GameAction, at!: ?MonoTime = None): Unit {
        if (let Some(now) <- at) { tick(now) }
        match (current) {
            case Paused(remaining) =>
                if (let Resume <- action) {
                    lastTick = at ?? MonoTime.now()
                    current = Running(remaining)
                }
            case Running(remaining) =>
                if (let Pause <- action) {
                    current = Paused(remaining)
                } else if (!tetris.hasFullRows) {
                    movePiece(action)
                }
            case _ => ()
        }
    }

    /**
     * Advance before input and on timer callbacks. Returns true when a step ran.
     */
    public func tick(now: MonoTime): Bool {
        let remaining = nextStep ?? return false
        if (now <= lastTick) { return false }
        let elapsed = now - lastTick
        lastTick = now
        advance(elapsed)
        elapsed >= remaining
    }

    /**
     * Advance the current game phase by elapsed time. Use this for manually driven sessions.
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
                points += clearPoints(tetris.compact())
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
        this(tetris, Idle, MonoTime.now(), 0)
    }

    @Frozen
    private GameSession(
        private let tetris: Tetris<PieceSource>,
        private var current: GameState,
        private var lastTick: MonoTime,
        private var points: Int64,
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
        if (!tetris.lock()) {
            current = GameOver
        } else if (tetris.hasFullRows) {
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
     * A piece locked entirely above the field or the next piece could not spawn.
     */
    | GameOver
}

/**
 * Points for one simultaneous clear, including hidden rows.
 */
const func clearPoints(rows: Int64) {
    match (rows) {
        case 1 => 100
        case 2 => 300
        case 3 => 500
        case 4 => 800
        case _ => 0
    }
}
