@NonProduct
features {}
package tetris.ui

import tetris.game.*

/**
 * Draws a session into Android Canvas callbacks using view dimensions in pixels.
 * The view supplies DisplayMetrics.density to match the half-point grid on iOS.
 */
protected class BoardRenderer {
    /**
     * Fits one snapshot to the surface and scales grid thickness by display density.
     */
    protected func draw(canvas: BoardCanvas, session: GameSession, width: Int32, height: Int32, density: Float32) {
        let bounds = BoardRect(0.0, 0.0, Float64(width), Float64(height))
        let layout = BoardLayout(bounds.x, bounds.y, bounds.width, bounds.height)
        session.snapshot(rows)
        drawBoard(canvas, layout, bounds, rows, session.clearingRows, session.skyline,
            lineWidth: 0.5 * Float64(density))
    }

    private let rows = Array(HEIGHT, repeat: 0u32)
}
