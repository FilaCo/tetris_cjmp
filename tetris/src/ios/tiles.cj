features {user.tetris.apple, os.ios}
package tetris

import tetris.game.*
import tetris.foundation.{UIImage, NSString}

import tetris.ui.*

private let images = Array(TILE_NAMES.size, { i => loadTile(TILE_NAMES[i]) })

func tileFor(kind: CellKind): ?UIImage {
    if (let Empty <- kind) { return None }
    images[tileIndex(kind)]
}

private func loadTile(name: String) {
    UIImage.imageNamed(NSString(name)).getOrThrow { => IllegalStateException("Missing tile image: ${name}") }
}
