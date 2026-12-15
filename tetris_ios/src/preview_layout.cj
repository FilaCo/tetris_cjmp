package tetris_ios

const TILES_PER_PIECE = 4

/**
 * Write the occupied offsets of a four-cell mask in row-major order.
 */
func unpackTiles(mask: UInt16, into!: Array<Int64>, start!: Int64 = 0) {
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
func previewCenter(offsets: Array<Int64>) {
    var left = 4
    var right = 0
    var top = 4
    var bottom = 0
    for (i in offsets) {
        left = min(left, i % 4)
        right = max(right, i % 4)
        top = min(top, i / 4)
        bottom = max(bottom, i / 4)
    }
    (Float64(left + right + 1) / 2.0, Float64(top + bottom + 1) / 2.0)
}
