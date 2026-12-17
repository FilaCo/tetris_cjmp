@NonProduct
features {}
package tetris.ui

import tetris.game.*

protected let TILE_NAMES = ["tile_i", "tile_o", "tile_t", "tile_s", "tile_z", "tile_j", "tile_l"]
protected let PIECE_NAMES = ["I", "O", "T", "S", "Z", "J", "L"]

protected const func tileIndex(kind: CellKind) {
    match (kind) {
        case I => 0
        case O => 1
        case T => 2
        case S => 3
        case Z => 4
        case J => 5
        case L => 6
        case Empty => -1
    }
}
