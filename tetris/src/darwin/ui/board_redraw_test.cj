features {user.tetris.apple, os.darwin}
package tetris.ui

import tetris.game.*
import std.collection.ArrayList
import std.unittest.*
import std.unittest.testmacro.*

@Test
private class BoardRedrawTest {
    @TestCase
    private func changingAnOccupiedCellRedrawsOnlyThatCell() {
        // arrange
        let before = [0o310u32, 0o200u32]
        let after = [0o350u32, 0o200u32]
        let regions = ArrayList<(Int64, Int64, Int64)>()

        // act
        invalidateChanges(before: before, after: after, previousHighlight: 0, nextHighlight: 0) { col, row, width =>
            regions.add((col, row, width))
        }

        // assert
        @Assert(1, regions.size)
        let (col, row, width) = regions[0]
        @Expect(1, col)
        @Expect(0, row)
        @Expect(1, width)
    }

    @TestCase[turnOn in [true, false]]
    private func highlightTransitionRedrawsTheWholeRow(turnOn: Bool) {
        // arrange
        let rows = [0u32, 0o2222222222u32]
        let rowBit = 1u32 << 1
        let previous = if (turnOn) { 0u32 } else { rowBit }
        let regions = ArrayList<(Int64, Int64, Int64)>()

        // act
        invalidateChanges(before: rows, after: rows,
            previousHighlight: previous, nextHighlight: previous ^ rowBit) { col, row, width =>
            regions.add((col, row, width))
        }

        // assert
        @Assert(1, regions.size)
        let (col, row, width) = regions[0]
        @Expect(0, col)
        @Expect(1, row)
        @Expect(WIDTH, width)
    }
}
