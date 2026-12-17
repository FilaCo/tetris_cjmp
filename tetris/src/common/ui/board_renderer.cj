@NonProduct
features {}
package tetris.ui

import tetris.game.*

/**
 * Keeps the last two frames so native views can repaint any clip between updates.
 */
protected class BoardRenderer {
    protected func capture(game: GameSession) {
        let spare = previous
        previous = rows
        rows = spare
        game.snapshot(rows)
        previousHighlight = highlighted
        highlighted = game.clearingRows
        previousSkyline = skyline
        skyline = game.skyline
    }

    protected func changes(invalidate: (Int64, Int64, Int64) -> Unit) {
        if (previousSkyline != skyline) { invalidate(0, SKYLINE_OFFSET, WIDTH) }
        invalidateChanges(before: previous, after: rows, previousHighlight: previousHighlight,
            nextHighlight: highlighted, invalidate: invalidate)
    }

    protected func draw(canvas: BoardCanvas, layout: BoardLayout, dirty: BoardRect, lineWidth!: Float64 = 0.5) {
        drawBoard(canvas, layout, dirty, rows, highlighted, skyline, lineWidth: lineWidth)
    }

    protected func drawPixels(canvas: BoardCanvas, width: Int32, height: Int32, density: Float32) {
        let bounds = BoardRect(0.0, 0.0, Float64(width), Float64(height))
        let layout = BoardLayout(bounds.x, bounds.y, bounds.width, bounds.height)
        draw(canvas, layout, bounds, lineWidth: 0.5 * Float64(density))
    }

    private var rows = Array(HEIGHT, repeat: 0u32)
    private var previous = Array(HEIGHT, repeat: 0u32)
    private var highlighted = 0u32
    private var previousHighlight = 0u32
    private var skyline = 0u32
    private var previousSkyline = 0u32
}
