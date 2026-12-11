package tetris

import std.math.countOnes
import std.unittest.*
import std.unittest.testmacro.*

@Test
private class GameSessionTest {
    @TestCase
    private func freshSessionWritesAnEmptyBoard() {
        // arrange
        let session = GameSession()
        let rows = Array<UInt16>(HEIGHT, repeat: FULL_ROW)

        // act
        session.snapshot(rows)

        // assert
        @Assert(rows, Array<UInt16>(HEIGHT, repeat: 0))
    }

    @TestCase
    private func newGameSpawnsOneVisibleTetromino() {
        // arrange
        let session = GameSession()
        let rows = Array<UInt16>(HEIGHT, repeat: 0)

        // act
        session.newGame()
        session.snapshot(rows)

        // assert
        var cells = 0
        for (row in rows) { cells += countOnes(row) }
        @Assert(cells, CELLS_PER_TETROMINO)
    }

    @TestCase[left in [true, false]]
    private func horizontalActionMovesThePieceOneColumn(left: Bool) {
        // arrange
        let session = GameSession()
        session.newGame()
        let before = Array<UInt16>(HEIGHT, repeat: 0)
        let after = Array<UInt16>(HEIGHT, repeat: 0)
        session.snapshot(before)

        // act
        session.apply(if (left) { GameAction.MoveLeft } else { GameAction.MoveRight })
        session.snapshot(after)

        // assert
        for (i in 0..HEIGHT) {
            let expected = if (left) { before[i] >> 1 } else { before[i] << 1 }
            @Assert(after[i], expected)
        }
    }

    @TestCase
    private func resumingAnActiveGamePreservesTheBoard() {
        // arrange
        let session = GameSession()
        session.newGame()
        let before = Array<UInt16>(HEIGHT, repeat: 0)
        let after = Array<UInt16>(HEIGHT, repeat: 0)
        session.snapshot(before)

        // act
        session.apply(GameAction.Resume)
        session.snapshot(after)

        // assert
        @Assert(after, before)
    }

    @TestCase
    private func advancingByZeroPreservesTheBoard() {
        // arrange
        let session = GameSession()
        session.newGame()
        let before = Array<UInt16>(HEIGHT, repeat: 0)
        let after = Array<UInt16>(HEIGHT, repeat: 0)
        session.snapshot(before)

        // act
        session.advance(Duration.Zero)
        session.snapshot(after)

        // assert
        @Assert(after, before)
    }

    @TestCase[size in [0, HEIGHT - 1, HEIGHT + 1]]
    private func snapshotRejectsWrongBufferSizeBeforeWriting(size: Int64) {
        // arrange
        let session = GameSession()
        let rows = Array<UInt16>(size, repeat: FULL_ROW)

        // act
        @AssertThrows[IllegalArgumentException](session.snapshot(rows))

        // assert
        @Assert(rows, Array<UInt16>(size, repeat: FULL_ROW))
    }

    @TestCase[value in random()]
    private func snapshotPreservesBuffersOfInvalidLength(value: Byte) {
        // arrange
        let length = Int64(value)
        let size = if (length < HEIGHT) { length } else { length + 1 }
        let session = GameSession()
        let expected = Array<UInt16>(size, { i => UInt16(i + 1) })
        let rows = expected.clone()

        // act
        @AssertThrows[IllegalArgumentException](session.snapshot(rows))

        // assert
        @Assert(rows, expected)
    }
}
