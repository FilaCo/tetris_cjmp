package tetris

import std.random.Random
import std.math.countOnes
import std.unittest.*
import std.unittest.testmacro.*
import std.unittest.mock.*
import std.unittest.mock.mockmacro.*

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
private class TetrisTest {
    @TestCase[left in [true, false]]
    private func rejectedMoveAtWallPreservesSnapshot(left: Bool) {
        // arrange
        let game = Tetris(RandomPieceSource(rnd: Random(BENCH_SEED)))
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
        let source = mock<PieceSource>()
        @On(source.next()).returns(PieceKind(HORIZONTAL_I_KEY)).times(2)
        let game = Tetris(source)
        let actual = Array<UInt32>(HEIGHT, repeat: 0)
        let expected = Array<UInt32>(HEIGHT, repeat: 0)
        expected[1] = 0o111100000

        // act
        game.start()
        game.snapshot(actual)

        // assert
        @Expect(expected, actual)
    }
}
