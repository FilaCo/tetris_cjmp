@NonProduct
features {}
package tetris.ui

import tetris.game.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
private class BoardRendererTest {
    private var tileCount = 0
    private var verticalLines = 0
    private var horizontalLines = 0

    @TestCase
    private func scalesTheGridToScreenDensity() {
        // arrange
        let session = GameSession()
        session.newGame()
        let canvas = pixelCanvas(
            { left, top, right, bottom =>
                if (right - left < bottom - top) {
                    verticalLines++
                    @Expect(1.5f32, right - left)
                } else {
                    horizontalLines++
                    @Expect(1.5f32, bottom - top)
                }
            },
            { _, _, _, _, _, _ => }
        )

        // act
        let renderer = BoardRenderer()
        renderer.capture(session)
        renderer.drawPixels(canvas, 300, 606, 3.0f32)

        // assert
        @Expect(WIDTH - 1, verticalLines)
        @Expect(HEIGHT - 1, horizontalLines)
    }

    @TestCase
    private func reusesRendererAcrossAnEmptyAndAnActiveSession() {
        // arrange
        let renderer = BoardRenderer()
        let session = GameSession()
        let canvas = pixelCanvas({ _, _, _, _ => }, { _, _, _, _, _, _ => tileCount++ })

        // act
        renderer.capture(session)
        renderer.drawPixels(canvas, 300, 606, 1.0f32)
        let emptyCount = tileCount
        session.newGame()
        session.apply(SoftDrop)
        renderer.capture(session)
        renderer.drawPixels(canvas, 300, 606, 1.0f32)

        // assert
        @Expect(0, emptyCount)
        @Expect(TILES_PER_PIECE, tileCount - emptyCount)
    }

    @TestCase
    private func onlyReportsDifferencesFromTheLastCapture() {
        // arrange
        let renderer = BoardRenderer()
        let session = GameSession()
        session.newGame()
        // Move every spawn shape clear of the separately invalidated skyline.
        for (_ in 0..3) {
            session.apply(SoftDrop)
        }

        // act
        renderer.capture(session)
        renderer.changes { _, _, width => changedCells += width }
        let first = changedCells
        renderer.capture(session)
        renderer.changes { _, _, width => changedCells += width }

        // assert
        @Expect(TILES_PER_PIECE, first)
        @Expect(first, changedCells)
    }

    private var changedCells = 0
}
