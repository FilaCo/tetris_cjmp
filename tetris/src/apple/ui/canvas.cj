@NonProduct
features {user.tetris.apple}
package tetris.ui

import tetris.game.*

/**
 * Forwards rectangles in points to the Apple drawing callbacks.
 */
public specific class BoardCanvas {
    /**
     * Binds the grid and tile callbacks for this surface.
     */
    public BoardCanvas(private let drawGrid: (BoardRect) -> Unit,
        private let drawTile: (BoardRect, CellKind, Bool) -> Unit) {}

    specific func grid(rect: BoardRect): Unit { drawGrid(rect) }

    specific func tile(rect: BoardRect, kind: CellKind, highlighted: Bool): Unit {
        drawTile(rect, kind, highlighted)
    }

    private specific init() {
        this({ _ => }, { _, _, _ => })
    }
}
