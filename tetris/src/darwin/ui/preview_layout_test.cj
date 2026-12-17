features {user.tetris.apple, os.darwin}
package tetris.ui

import std.unittest.*
import std.unittest.testmacro.*

@Test
private class PreviewLayoutTest {
    @TestCase
    private func centreUsesOccupiedBounds() {
        // arrange
        let offsets = Array(TILES_PER_PIECE, repeat: 0)

        // act
        unpackTiles(0x00F0u16, into: offsets)
        let bar = previewCenter(offsets)
        unpackTiles(0x0311u16, into: offsets)
        let corner = previewCenter(offsets)

        // assert
        @Expect(2.0, bar[0])
        @Expect(1.5, bar[1])
        @Expect(1.0, corner[0])
        @Expect(1.5, corner[1])
    }

    @TestCase
    private func adjacentMasksHaveIndependentOffsets() {
        // arrange
        let offsets = Array(2 * TILES_PER_PIECE, repeat: 0)

        // act
        unpackTiles(0x0027u16, into: offsets)
        unpackTiles(0x8888u16, into: offsets, start: TILES_PER_PIECE)

        // assert
        @Expect([0, 1, 2, 5, 3, 7, 11, 15], offsets)
    }
}
