features {user.tetris.android, os.android}
package tetris.ui

import tetris.game.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
private class AndroidCanvasTest {
    private var tiles = 0
    private var lines = 0

    @TestCase
    private func forwardsPixelEdgesAndSkipsCellsOutsideTheClip() {
        // arrange
        let board = Array(HEIGHT, repeat: 0u32)
        board[0] = 0o321u32
        let canvas = BoardCanvas(
            { left, top, right, bottom =>
                lines++
                @Expect(35.0f32, left)
                @Expect(36.0f32, right)
            },
            { left, top, right, bottom, kind, flash =>
                tiles++
                @Expect(35.0f32, left)
                @Expect(16.0f32, top)
                @Expect(65.0f32, right)
                @Expect(46.0f32, bottom)
                @Expect(true, flash)
            }
        )

        // act
        drawBoard(canvas, BoardLayout(5.0, 10.0, 300.0, 606.0), BoardRect(35.0, 16.0, 30.0, 30.0),
            board, 1, 0, lineWidth: 1.0)

        // assert
        @Expect(1, tiles)
        @Expect(1, lines)
    }
}
