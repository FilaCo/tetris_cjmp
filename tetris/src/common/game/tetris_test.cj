@NonProduct
features {}
package tetris.game

import std.random.Random
import std.math.countOnes
import std.unittest.*
import std.unittest.testmacro.*

const CELLS_PER_TETROMINO = 4

private const HORIZONTAL_I_KEY = 0b001_00u8

@Test
private class ActivePieceTest {
    @TestCase[value in random()]
    private func everyTetrominoOccupiesFourCells(value: Byte) {
        // arrange
        let piece = ActivePiece(PieceKind(FIRST_PIECE_KEY + value % Byte(PLAYABLE_KEY_COUNT)))

        // act
        let mask = piece.boardMask()

        // assert
        @Expect(CELLS_PER_TETROMINO, countOnes(mask))
    }
}

@Test
private class BagPieceSourceTest {
    @TestCase[value in random()]
    private func eachBagContainsEveryPieceOnce(value: Byte) {
        // arrange
        let source = BagPieceSource(rnd: Random(BENCH_SEED))
        for (_ in 0..Int64(value)) {
            source.next()
        }

        // act
        source.reset()
        let bags = Array(3, { _ =>
            let counts = Array<Int64>(TETROMINO_COUNT, repeat: 0)
            for (_ in 0..TETROMINO_COUNT) {
                let code = source.next().packed >> ROTATION_BITS
                counts[Int64(code) - 1]++
            }
            counts
        })

        // assert
        for (counts in bags) {
            @Expect(Array<Int64>(TETROMINO_COUNT, repeat: 1), counts)
        }
    }
}

@Test
private class TetrisTest {
    @TestCase[left in [true, false]]
    private func rejectedMoveAtWallPreservesSnapshot(left: Bool) {
        // arrange
        let game = Tetris(BagPieceSource(rnd: Random(BENCH_SEED)))
        game.start()
        let move = { => if (left) { game.tryMoveLeft() } else { game.tryMoveRight() } }
        for (_ in 0..WIDTH) {
            if (!move()) { break }
        }
        let before = Array<UInt32>(HEIGHT, repeat: 0)
        let after = Array<UInt32>(HEIGHT, repeat: 0)
        game.snapshot(before)
        let wall = if (left) { CELL_MASK } else { CELL_MASK << (CELL_BITS * (WIDTH - 1)) }

        @PowerAssert(before.any { row => (row & wall) != 0 })

        // act
        let moved = move()
        game.snapshot(after)

        // assert
        @Expect(!moved)
        @Expect(before, after)
    }

    @TestCase
    private func startDrawsTheActiveAndNextPieces() {
        // arrange
        let source = CountingSource()
        let game = Tetris(source)
        let actual = Array<UInt32>(HEIGHT, repeat: 0)
        let expected = Array<UInt32>(HEIGHT, repeat: 0)
        expected[0] = 0o1111000

        // act
        game.start()
        game.snapshot(actual)

        // assert
        @Expect(1, source.resets)
        @Expect(PREVIEW_COUNT + 1, source.draws)
        @Expect(expected, actual)
    }
}

private class CountingSource <: PieceSource {
    /**
     * Records a new session.
     */
    public func reset(): Unit { resets++ }

    /**
     * Counts draws and supplies a horizontal bar.
     */
    public func next(): PieceKind {
        draws++
        PieceKind(HORIZONTAL_I_KEY)
    }

    var resets = 0
    var draws = 0
}
