@NonProduct
features {}
package tetris.ui

/**
 * Number of offsets occupied by one preview.
 */
public const TILES_PER_PIECE: Int64 = 4

/**
 * Write the occupied offsets of a four-cell mask in row-major order.
 */
public func unpackTiles(mask: UInt16, into!: Array<Int64>, start!: Int64 = 0): Unit {
    var index = start
    for (i in 0..16) {
        if ((mask & (1u16 << i)) == 0) { continue }
        into[index] = i
        index++
        if (index == start + TILES_PER_PIECE) { return }
    }
}

/**
 * Centre of the occupied bounds, measured in cells.
 */
public func previewCenter(offsets: Array<Int64>): (Float64, Float64) {
    var left = 4
    var right = 0
    var top = 4
    var bottom = 0
    for (i in offsets) {
        left = smaller(left, i % 4)
        right = larger(right, i % 4)
        top = smaller(top, i / 4)
        bottom = larger(bottom, i / 4)
    }
    (Float64(left + right + 1) / 2.0, Float64(top + bottom + 1) / 2.0)
}

/**
 * Tile in a square preview, centred on the occupied bounds.
 */
protected func previewTile(area: BoardRect, offset: Int64, center: (Float64, Float64)) {
    let cell = area.width / 5.0
    BoardRect(area.x + area.width / 2.0 + (Float64(offset % 4) - center[0]) * cell,
        area.y + area.height / 2.0 + (Float64(offset / 4) - center[1]) * cell, cell, cell)
}
