package tetris

import std.random.Random
import std.math.countOnes
import std.unittest.*
import std.unittest.testmacro.*
import std.unittest.mock.*
import std.unittest.mock.mockmacro.*

private const CELLS_PER_TETROMINO = 4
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
        @Assert(countOnes(mask), CELLS_PER_TETROMINO)
    }
}

@Test
private class TetrisTest {
    @TestCase[left in [true, false]]
    private func rejectedMoveAtWallPreservesSnapshot(left: Bool) {
        // arrange
        let game = Tetris(RandomPieceSource(rnd: Random(42)))
        game.start()
        let move = { => if (left) { game.tryMoveLeft() } else { game.tryMoveRight() } }
        for (_ in 0..WIDTH) {
            if (!move()) { break }
        }
        let before = Array<UInt16>(HEIGHT, repeat: 0)
        let after = Array<UInt16>(HEIGHT, repeat: 0)
        game.snapshot(before)
        let wall = if (left) { 1u16 } else { 1u16 << (WIDTH - 1) }

        // act
        let moved = move()
        game.snapshot(after)

        // assert
        @Assert(before.any { row => (row & wall) != 0 })
        @Assert(!moved)
        @Assert(after, before)
    }

    @TestCase
    private func startDrawsTheActiveAndNextPieces() {
        // arrange
        let source = mock<PieceSource>()
        @On(source.next()).returns(PieceKind(HORIZONTAL_I_KEY)).times(2)
        let game = Tetris(source)
        let actual = Array<UInt16>(HEIGHT, repeat: 0)
        let expected = Array<UInt16>(HEIGHT, repeat: 0)
        expected[1] = 0b01_1110_0000

        // act
        game.start()
        game.snapshot(actual)

        // assert
        @Assert(actual, expected)
    }
}
