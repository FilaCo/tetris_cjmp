features {user.tetris.apple, os.ios}
package tetris

import tetris.game.*
import tetris.foundation.{UIImage, NSString}

private let iTile = loadTile("tile_i")
private let oTile = loadTile("tile_o")
private let tTile = loadTile("tile_t")
private let sTile = loadTile("tile_s")
private let zTile = loadTile("tile_z")
private let jTile = loadTile("tile_j")
private let lTile = loadTile("tile_l")

func tileFor(kind: CellKind): ?UIImage {
    match (kind) {
        case Empty => None
        case I => iTile
        case O => oTile
        case T => tTile
        case S => sTile
        case Z => zTile
        case J => jTile
        case L => lTile
    }
}

private func loadTile(name: String) {
    UIImage.imageNamed(NSString(name)).getOrThrow { => IllegalStateException("Missing tile image: ${name}") }
}
