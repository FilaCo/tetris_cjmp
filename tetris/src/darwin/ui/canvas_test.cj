features {user.tetris.apple, os.darwin}
package tetris.ui

import tetris.game.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
private class IOSCanvasTest {
    private var tiles = 0
    private var lines = 0

    @TestCase[sample in [(0.0, 0), (1.0, 1), (30.0, 1), (31.0, 2), (300.0, WIDTH - 1)]]
    private func clipsRowsAndColumnsAtCellEdges(sample: (Float64, Int64)) {
        // arrange
        tiles = 0
        lines = 0
        let (width, expected) = sample
        let board = Array(HEIGHT, repeat: 0o1111111111u32)
        let canvas = BoardCanvas({ _ => lines++ }, { _, _, _ => tiles++ })
        let region = BoardRect(30.0, 36.0, width, 30.0)
        let layout = BoardLayout(0.0, 0.0, 300.0, 606.0)

        // act
        drawBoard(canvas, layout, region, board, 0, 1)

        // assert
        @Expect(expected, tiles)
        if (width == 0.0) { @Expect(0, lines) }
    }

    @TestCase
    private func drawsSkylineBeforeHighlightedCells() {
        // arrange
        tiles = 0
        lines = 0
        let board = Array(HEIGHT, repeat: 0u32)
        board[0] = 0o20u32
        let canvas = BoardCanvas(
            { _ => lines++ },
            { rect, kind, flash =>
                @Expect(30.0, rect.width)
                @Expect(30.0, rect.height)
                if (tiles == 0) {
                    @Expect(0.0, rect.x)
                    @Expect(-24.0, rect.y)
                    @Expect(false, flash)
                    @Expect(true, (if (let I <- kind) { true } else { false }))
                } else {
                    @Expect(30.0, rect.x)
                    @Expect(6.0, rect.y)
                    @Expect(true, flash)
                }
                tiles++
            }
        )

        // act
        drawBoard(canvas, BoardLayout(0.0, 0.0, 300.0, 606.0), BoardRect(0.0, 0.0, 300.0, 606.0),
            board, 1, 1)

        // assert
        @Expect(2, tiles)
        @Expect(WIDTH + HEIGHT - 2, lines)
    }
}

@Test
private class BoardDrawingBench {
    private let board = Array(HEIGHT, repeat: 0o1234567123u32)
    private let layout = BoardLayout(0.0, 0.0, 300.0, 606.0)
    private let bounds = BoardRect(0.0, 0.0, 300.0, 606.0)
    private let dirty = BoardRect(90.0, 306.0, 30.0, 30.0)
    private var calls = 0

    @Bench
    private func fullBoard() { draw(bounds) }

    @Bench
    private func singleCell() { draw(dirty) }

    private func draw(region: BoardRect) {
        let canvas = BoardCanvas({ _ => calls++ }, { _, _, _ => calls++ })
        drawBoard(canvas, layout, region, board, 0, 0)
    }
}
