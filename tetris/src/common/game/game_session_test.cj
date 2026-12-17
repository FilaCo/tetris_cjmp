@NonProduct
features {}
package tetris.game

import std.time.MonoTime
import std.unittest.*
import std.unittest.testmacro.*

private const J_CODE = 6u8
private const L_CODE = 7u8

@Test
private class GameSessionTest {
    @TestCase
    private func freshSessionWritesAnEmptyBoard() {
        // arrange
        let session = GameSession()
        let rows = Array<UInt32>(HEIGHT, repeat: FULL_ROW)

        // act
        session.snapshot(rows)

        // assert
        @Expect(Array<UInt32>(HEIGHT, repeat: 0), rows)
    }

    @TestCase[left in [true, false]]
    private func horizontalActionMovesThePieceOneColumn(left: Bool) {
        // arrange
        let session = GameSession()
        session.newGame()
        let before = Array<UInt32>(HEIGHT, repeat: 0)
        let after = Array<UInt32>(HEIGHT, repeat: 0)
        session.snapshot(before)

        // act
        session.apply(if (left) { MoveLeft } else { MoveRight })
        session.snapshot(after)

        // assert
        for (i in 0..HEIGHT) {
            let expected = if (left) { before[i] >> CELL_BITS } else { before[i] << CELL_BITS }
            @Expect(expected, after[i])
        }
    }

    @TestCase
    private func resumingAnActiveGamePreservesTheBoard() {
        // arrange
        let session = GameSession()
        session.newGame()
        let before = Array<UInt32>(HEIGHT, repeat: 0)
        let after = Array<UInt32>(HEIGHT, repeat: 0)
        session.snapshot(before)

        // act
        session.apply(Resume)
        session.snapshot(after)

        // assert
        @Expect(before, after)
    }

    @TestCase
    private func advancingByZeroPreservesTheBoard() {
        // arrange
        let session = GameSession()
        session.newGame()
        let before = Array<UInt32>(HEIGHT, repeat: 0)
        let after = Array<UInt32>(HEIGHT, repeat: 0)
        session.snapshot(before)

        // act
        session.advance(Duration.Zero)
        session.snapshot(after)

        // assert
        @Expect(before, after)
    }

    @TestCase[size in [0, HEIGHT - 1, HEIGHT + 1]]
    private func snapshotRejectsWrongBufferSizeBeforeWriting(size: Int64) {
        // arrange
        let session = GameSession()
        let rows = Array<UInt32>(size, repeat: FULL_ROW)

        // act
        @ExpectThrows[IllegalArgumentException](session.snapshot(rows))

        // assert
        @Expect(Array<UInt32>(size, repeat: FULL_ROW), rows)
    }

    @TestCase[value in random()]
    private func snapshotPreservesBuffersOfInvalidLength(value: Byte) {
        // arrange
        let length = Int64(value)
        let size = if (length < HEIGHT) { length } else { length + 1 }
        let session = GameSession()
        let expected = Array<UInt32>(size, { i => UInt32(i + 1) })
        let rows = expected.clone()

        // act
        @ExpectThrows[IllegalArgumentException](session.snapshot(rows))

        // assert
        @Expect(expected, rows)
    }
}

private class FixedSource <: PieceSource {
    /**
     * Keeps the fixed piece unchanged.
     */
    public func reset(): Unit {}

    /**
     * Supplies the configured piece.
     */
    public func next(): PieceKind { PieceKind(tetromino: kind) }

    FixedSource(private let kind: Byte) {}
}

private class StackSource <: PieceSource {
    /**
     * Restarts the stack sequence.
     */
    public func reset(): Unit { count = 0 }

    /**
     * Supplies bars followed by squares.
     */
    public func next(): PieceKind {
        count++
        PieceKind(tetromino: if (count <= bars) { I_CODE } else { O_CODE })
    }

    StackSource(private let bars: Int64, private var count!: Int64 = 0) {}
}

private class SequenceSource <: PieceSource {
    /**
     * Starts the sequence at the I piece.
     */
    public func reset(): Unit { code = I_CODE }

    /**
     * Cycles through the seven pieces.
     */
    public func next(): PieceKind {
        let kind = PieceKind(tetromino: code)
        code = code % Byte(TETROMINO_COUNT) + 1
        kind
    }

    init() { this(I_CODE) }

    private SequenceSource(private var code: Byte) {}
}

@Test
private class GameSessionCycleTest {
    private func fillBottomRows(game: GameSession) {
        for (x in 0..(WIDTH / 2)) {
            for (_ in 0..WIDTH) {
                game.apply(MoveLeft)
            }
            for (_ in 0..(2 * x)) {
                game.apply(MoveRight)
            }
            game.apply(HardDrop)
        }
    }

    private func image(game: GameSession) {
        let rows = Array<UInt32>(HEIGHT, repeat: 0)
        game.snapshot(rows)
        rows
    }

    @TestCase[index in 0..TETROMINO_COUNT]
    private func entryShowsOnlyTheBottomRowUntilGravity(index: Int64) {
        // arrange
        // One octal digit per cell, with the leftmost column in the low bits.
        let top: Array<UInt32> = [0, 0o220000, 0o30000, 0o440000, 0o55000, 0o6000, 0o700000]
        let bottom: Array<UInt32> = [0o1111000, 0o220000, 0o333000, 0o44000, 0o550000, 0o666000, 0o777000]
        let game = GameSession(Tetris(FixedSource(Byte(index + 1))))

        // act
        game.newGame()
        let entry = image(game)
        let skyline = game.skyline
        game.advance(Duration.millisecond * (GRAVITY_INTERVAL_MS - 1))
        let waiting = image(game)
        game.advance(Duration.millisecond)
        let visible = image(game)

        // assert
        let expected = Array<UInt32>(HEIGHT, repeat: 0)
        expected[0] = bottom[index]
        @Expect(top[index], skyline)
        @Expect(0, game.skyline)
        @Expect(expected, entry)
        @Expect(entry, waiting)
        expected[0] = top[index]
        expected[1] = bottom[index]
        @Expect(expected, visible)
    }

    @TestCase
    private func partialLockBlocksOverlappingSpawn() {
        // arrange
        let game = GameSession(Tetris(StackSource(HEIGHT - 1)))
        game.newGame()
        for (_ in 0..(HEIGHT - 1)) {
            game.apply(HardDrop)
        }
        @Assert(if (let Running(_) <- game.state) { true } else { false })

        // act
        game.apply(HardDrop)

        // assert
        @Expect(if (let GameOver <- game.state) { true } else { false })
        @Expect(0o220000, game.skyline)
        @Expect(0o220000, image(game)[0])
    }

    @TestCase[bars in [HEIGHT - 1, HEIGHT]]
    private func onlyFullyHiddenLocksEndPlay(bars: Int64) {
        // arrange
        let hidden = bars == HEIGHT
        let game = GameSession(Tetris(StackSource(bars)))
        game.newGame()
        for (_ in 0..bars) {
            for (_ in 0..WIDTH) {
                game.apply(MoveLeft)
            }
            if (hidden) { game.apply(MoveRight) }
            game.apply(HardDrop)
        }

        // Lock O in columns 2-3, clear of the next spawn in columns 4-5.
        // A full stack extends to column 4 to block the automatic entry step.
        game.apply(MoveLeft)
        game.apply(MoveLeft)
        @Assert(0o2200, game.skyline)

        // act
        game.apply(HardDrop)

        // assert
        if (hidden) {
            @Expect(if (let GameOver <- game.state) { true } else { false })
            @Expect(0o2200, game.skyline)
        } else {
            @Expect(if (let Running(_) <- game.state) { true } else { false })
            @Expect(0o222200, game.skyline)
            @Expect(0o222200, image(game)[0])
        }
    }

    @TestCase[code in [J_CODE, L_CODE]]
    private func horizontalSpawnReturnsFromRightOrientationAtLeftWall(code: Byte) {
        // arrange
        let game = GameSession(Tetris(FixedSource(code)))
        game.newGame()
        game.apply(SoftDrop)
        game.apply(RotateCw)
        for (_ in 0..WIDTH) {
            game.apply(MoveLeft)
        }

        // act
        game.apply(RotateCcw)
        let rows = image(game)

        // assert
        @Expect(if (code == J_CODE) { 0o6u32 } else { 0o700u32 }, rows[0])
        @Expect(if (code == J_CODE) { 0o666u32 } else { 0o777u32 }, rows[1])
    }

    @TestCase[rows in [0, 1, 2, 3, 4]]
    private func pointsForSimultaneousClear(rows: Int64) {
        // arrange
        let expected = [0, 100, 300, 500, 800]

        // act
        let points = clearPoints(rows)

        // assert
        @Expect(expected[rows], points)
    }

    @TestCase
    private func scoreChangesOnlyOnCompactionAndResetsOnRestart() {
        // arrange
        let game = GameSession(Tetris(FixedSource(O_CODE)))
        game.newGame()
        fillBottomRows(game)

        // act
        game.apply(Pause)
        game.advance(Duration.second)
        let paused = game.score
        game.apply(Resume)
        game.advance(Duration.second)
        let cleared = game.score
        game.newGame()

        // assert
        @Expect(0, paused)
        @Expect(300, cleared)
        @Expect(0, game.score)
    }

    @TestCase
    private func previewsShiftOnlyOnSpawn() {
        // arrange
        let game = GameSession(Tetris(SequenceSource()))
        game.newGame()
        let before = Array(PREVIEW_COUNT, { i => game.preview(i)[1] })

        // act
        game.apply(RotateCw)
        game.apply(MoveLeft)
        let moved = Array(PREVIEW_COUNT, { i => game.preview(i)[1] })
        game.apply(HardDrop)
        let after = Array(PREVIEW_COUNT, { i => game.preview(i)[1] })
        let spawned = image(game)

        // assert
        @Expect(before, moved)
        for (i in 0..PREVIEW_COUNT) {
            @Expect(ActivePiece(PieceKind(tetromino: UInt8(i + 2))).boardMask(), before[i])
            @Expect(ActivePiece(PieceKind(tetromino: UInt8(i + 3))).boardMask(), after[i])
        }
        @Expect(if (let O <- cellAt(spawned[0], WIDTH / 2)) { true } else { false })
    }

    @TestCase
    private func repeatedPausePreservesThePendingGravityStep() {
        // arrange
        let game = GameSession(Tetris(FixedSource(I_CODE)))
        game.newGame()
        game.advance(Duration.millisecond * (GRAVITY_INTERVAL_MS - 1))
        let before = image(game)

        // act
        game.apply(Pause)
        game.apply(Pause)
        game.apply(HardDrop)
        game.advance(Duration.second)
        let pausedState = game.state
        let duringPause = image(game)

        game.apply(Resume)
        game.advance(Duration.millisecond)

        // assert
        @Expect(if (let Paused(time) <- pausedState) { time == Duration.millisecond } else { false })
        @Expect(before, duringPause)
        @Expect(if (let Running(time) <- game.state) { time == Duration.millisecond * GRAVITY_INTERVAL_MS } else { false })
        @Expect(before[0], image(game)[1])
    }

    @TestCase
    private func clockSchedulesGravityAfterClearingRows() {
        // arrange
        let game = GameSession(Tetris(FixedSource(O_CODE)))
        let start = MonoTime.now()
        game.newGame(now: start)
        fillBottomRows(game)
        let delay = game.nextStep

        // act
        let cleared = game.tick(start + Duration.millisecond * CLEAR_INTERVAL_MS)
        let gravity = game.nextStep
        let spawned = image(game)
        game.apply(MoveRight)

        // assert
        @Expect(Some(Duration.millisecond * CLEAR_INTERVAL_MS), delay)
        @Expect(cleared)
        @Expect(0, game.clearingRows)
        @Expect(Some(Duration.millisecond * GRAVITY_INTERVAL_MS), gravity)
        @Expect(0, spawned[HEIGHT - 1])
        @Expect(spawned[0] != image(game)[0])
    }

    @TestCase
    private func clearAndCarryElapsedTime() {
        // arrange
        let game = GameSession(Tetris(FixedSource(O_CODE)))
        game.newGame()

        // act
        fillBottomRows(game)

        let full = image(game)
        let clearingMask = game.clearingRows

        game.advance(Duration.millisecond * (CLEAR_INTERVAL_MS - 1))
        game.apply(Pause)
        game.advance(Duration.second)
        game.apply(Resume)
        game.apply(HardDrop)
        let afterResume = image(game)

        game.advance(Duration.millisecond * GRAVITY_INTERVAL_MS)
        let spawned = image(game)
        let compactedMask = game.clearingRows
        game.advance(Duration.millisecond)

        // assert
        @Expect(0o2222222222, full[HEIGHT - 1])
        @Expect(full[HEIGHT - 1], full[HEIGHT - 2])
        @Expect(0b11u32 << (HEIGHT - 2), clearingMask)
        @Expect(full, afterResume)
        @Expect(0, compactedMask)
        @Expect(0, spawned[HEIGHT - 1])
        @Expect(spawned[0] != 0)
        @Expect(0, spawned[1])
        @Expect(spawned[0], image(game)[1])
    }

    @TestCase
    private func softDropResetsGravityAndRestartClearsStack() {
        // arrange
        let game = GameSession(Tetris(FixedSource(I_CODE)))
        game.newGame()
        let initial = image(game)

        // act
        game.advance(Duration.millisecond * (GRAVITY_INTERVAL_MS - 1))
        game.apply(SoftDrop)
        let moved = image(game)

        game.apply(Pause)
        game.advance(Duration.second)
        game.apply(Resume)
        game.advance(Duration.millisecond * (GRAVITY_INTERVAL_MS - 1))
        let beforeGravity = image(game)
        game.advance(Duration.millisecond)
        let afterGravity = image(game)

        for (_ in 0..(HEIGHT + 1)) {
            game.apply(HardDrop)
        }
        let finalState = game.state

        game.newGame()

        // assert
        @Expect(moved, beforeGravity)
        @Expect(initial[0], afterGravity[2])
        @Expect(if (let GameOver <- finalState) { true } else { false })
        @Expect(initial, image(game))
    }

    @TestCase
    private func verticalIAtLeftWallKicksRight() {
        // arrange
        let game = GameSession(Tetris(FixedSource(I_CODE)))
        game.newGame()
        game.apply(RotateCw)
        for (_ in 0..WIDTH) {
            game.apply(MoveLeft)
        }

        // act
        game.apply(RotateCcw)

        // assert
        @Expect(0o1111, image(game)[0])
    }

    @TestCase
    private func floorKickBeforeLock() {
        // arrange
        let game = GameSession(Tetris(FixedSource(I_CODE)))
        game.newGame()
        game.advance(Duration.millisecond * ((HEIGHT - 1) * GRAVITY_INTERVAL_MS))

        // act
        game.apply(RotateCw)
        let rows = image(game)

        // assert
        let kickedColumn = WIDTH / 2 + 1
        for (y in (HEIGHT - MASK_SIDE)..HEIGHT) {
            @Expect(1u32 << (CELL_BITS * kickedColumn), rows[y])
        }
    }

    @TestCase
    private func stackBlocksEveryKickInsideWell() {
        // arrange
        let game = GameSession(Tetris(FixedSource(I_CODE)))
        game.newGame()
        for (_ in 0..6) {
            for (_ in 0..WIDTH) {
                game.apply(MoveLeft)
            }
            game.apply(HardDrop)
            for (_ in 0..WIDTH) {
                game.apply(MoveRight)
            }
            game.apply(HardDrop)
        }
        game.apply(RotateCw)
        game.apply(MoveLeft)
        game.advance(Duration.millisecond * ((HEIGHT - MASK_SIDE + 1) * GRAVITY_INTERVAL_MS))
        let before = image(game)

        // act
        game.apply(RotateCcw)

        // assert
        @Expect(before, image(game))
    }
}
