@NonProduct
features {}
package tetris.ui

import tetris.game.*

/**
 * Receives grid lines and tiles in the layout's coordinate system.
 */
protected class BoardCanvas {
    /**
     * Injects the two drawing operations for a surface or test recorder.
     */
    protected BoardCanvas(let grid: (BoardRect) -> Unit, let tile: (BoardRect, CellKind, Bool) -> Unit) {}
}

/**
 * Converts drawing rectangles to pixel edges at the native canvas boundary.
 */
protected func pixelCanvas(grid: (Float32, Float32, Float32, Float32) -> Unit,
    tile: (Float32, Float32, Float32, Float32, CellKind, Bool) -> Unit) {
    BoardCanvas(
        { r => grid(Float32(r.x), Float32(r.y), Float32(r.x + r.width), Float32(r.y + r.height)) },
        { r, kind, flash =>
            tile(Float32(r.x), Float32(r.y), Float32(r.x + r.width), Float32(r.y + r.height), kind, flash)
        }
    )
}

/**
 * Draws the grid and occupied cells intersecting the dirty region over a prepared background.
 */
protected func drawBoard(canvas: BoardCanvas, layout: BoardLayout, dirty: BoardRect, board: Array<UInt32>,
    highlighted: UInt32, skyline: UInt32, lineWidth!: Float64 = 0.5): Unit {
    if (dirty.width <= 0.0 || dirty.height <= 0.0 || layout.cellSize <= 0.0) { return }

    for (col in 1..WIDTH) {
        let column = layout.rect(col: col, row: 0, width: 1, height: HEIGHT)
        let line = BoardRect(column.x, column.y, lineWidth, column.height)
        if (line.intersects(dirty)) { canvas.grid(line) }
    }
    for (row in 1..HEIGHT) {
        let band = layout.rect(col: 0, row: row, width: WIDTH, height: 1)
        let line = BoardRect(band.x, band.y, band.width, lineWidth)
        if (line.intersects(dirty)) { canvas.grid(line) }
    }

    // All visible rows share the same horizontal clip.
    var first = 0
    var end = WIDTH
    while (first < end && layout.columnX(first) + layout.cellSize <= dirty.x) {
        first++
    }
    while (end > first && layout.columnX(end - 1) >= dirty.x + dirty.width) {
        end--
    }
    if (first == end) { return }

    // The native view clips the skyline to the bottom strip of a full tile.
    for (row in SKYLINE_OFFSET..HEIGHT) {
        let bits = if (row == SKYLINE_OFFSET) { skyline } else { board[row] }
        if (bits == 0) { continue }
        let band = layout.rect(col: 0, row: row, width: WIDTH, height: 1)
        if (!band.intersects(dirty)) { continue }

        let flash = row >= 0 && (highlighted & (1u32 << row)) != 0
        for (col in first..end) {
            let kind = cellAt(bits, col)
            if (let Empty <- kind) { continue }
            let cell = layout.rect(col: col, row: row, width: 1, height: 1)
            canvas.tile(cell, kind, flash)
        }
    }
}
