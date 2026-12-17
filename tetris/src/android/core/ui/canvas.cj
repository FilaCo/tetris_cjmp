@NonProduct
features {user.tetris.android}
package tetris.ui

import tetris.game.*

/**
 * Converts drawing rectangles to pixel edges for Android Canvas.
 */
public specific class BoardCanvas {
    /**
     * Binds the grid and tile callbacks for this surface.
     */
    public BoardCanvas(private let drawGrid: (Float32, Float32, Float32, Float32) -> Unit,
        private let drawTile: (Float32, Float32, Float32, Float32, CellKind, Bool) -> Unit) {}

    specific func grid(rect: BoardRect): Unit {
        drawGrid(Float32(rect.x), Float32(rect.y), Float32(rect.x + rect.width), Float32(rect.y + rect.height))
    }

    specific func tile(rect: BoardRect, kind: CellKind, highlighted: Bool): Unit {
        drawTile(Float32(rect.x), Float32(rect.y), Float32(rect.x + rect.width), Float32(rect.y + rect.height),
            kind, highlighted)
    }

    private specific init() {
        this({ _, _, _, _ => }, { _, _, _, _, _, _ => })
    }
}
