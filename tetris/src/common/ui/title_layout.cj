@NonProduct
features {}
package tetris.ui

import tetris.game.*

protected let LOGO = [("T", PEACH), ("E", MINT), ("T", LILAC), ("R", PEACH), ("I", MINT), ("S", LILAC)]

/**
 * Decorative tiles in stable order for reusable image views.
 */
protected class TitleLayout {
    protected let tiles: Array<(CellKind, BoardRect)>

    protected init(w: Float64, h: Float64) {
        let side = smaller(46.0, smaller(w * 0.085, h * 0.048))
        let groups = [
            (CellKind.T, 0x27u16, -0.45 * side, h * 0.12),
            (CellKind.O, 0x33u16, w - 2.4 * side, h * 0.055),
            (CellKind.S, 0x36u16, 0.55 * side, h - 2.4 * side),
            (CellKind.L, 0x311u16, w - 1.65 * side, h - 3.5 * side)
        ]
        let offsets = Array(groups.size * TILES_PER_PIECE, repeat: 0)
        for (i in 0..groups.size) {
            unpackTiles(groups[i][1], into: offsets, start: i * TILES_PER_PIECE)
        }
        tiles = Array(offsets.size, { i =>
            let (kind, _, x, y) = groups[i / TILES_PER_PIECE]
            let p = offsets[i]
            (kind, BoardRect(x + Float64(p % 4) * side, y + Float64(p / 4) * side, side, side))
        })
    }
}
