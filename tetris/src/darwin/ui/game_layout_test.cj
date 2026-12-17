features {user.tetris.apple, os.darwin}
package tetris.ui

import tetris.game.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
private class GameLayoutTest {
    @TestCase
    private func headerAndFieldFitPortraitScreens() {
        // arrange
        let sizes = [(320.0, 480.0), (375.0, 812.0), (430.0, 932.0), (768.0, 1024.0)]
        for ((w, h) in sizes) {
            // act
            let layout = GameLayout(w, h)
            let board = layout.board
            let last = layout.preview(PREVIEW_COUNT - 1)

            // assert
            @Expect(w, board.x * 2.0 + board.width)
            @Expect(board.width * 2.0 + BoardLayout.skylineHeight(board.width), board.height)
            @Expect(layout.rim.y + layout.rim.height <= h)
            @Expect(layout.score.x + layout.score.width <= layout.preview(0).x)
            @Expect(last.x + last.width <= layout.pause.x)
            @Expect(layout.pause.y + layout.pause.height <= layout.rim.y)
            @Expect(layout.pause.x + layout.pause.width <= w)
        }
    }

    @TestCase
    private func previewIncludesTheFrameOrigin() {
        // arrange
        let area = BoardRect(10.0, 30.0, 50.0, 50.0)
        let offsets = Array(TILES_PER_PIECE, repeat: 0)
        unpackTiles(0x00F0u16, into: offsets)

        // act
        let first = previewTile(area, offsets[0], previewCenter(offsets))

        // assert
        @Expect(15.0, first.x)
        @Expect(50.0, first.y)
        @Expect(10.0, first.width)
    }

    @TestCase
    private func titleUsesStableArtworkAcrossResizes() {
        // arrange
        let initial = TitleLayout(0.0, 0.0)

        // act
        let layout = TitleLayout(400.0, 800.0)

        // assert
        @Assert(4 * TILES_PER_PIECE, layout.tiles.size)
        @Expect("tile_t", TILE_NAMES[tileIndex(layout.tiles[0][0])])
        @Expect("L", PIECE_NAMES[tileIndex(layout.tiles[15][0])])
        for (i in 0..layout.tiles.size) {
            @Expect(tileIndex(initial.tiles[i][0]), tileIndex(layout.tiles[i][0]))
            @Expect(34.0, layout.tiles[i][1].width)
        }
    }
}
