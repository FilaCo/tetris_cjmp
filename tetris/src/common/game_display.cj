@NonProduct
features {}
package tetris

import tetris.game.PREVIEW_COUNT
import tetris.ui.*

common class HudView {
    // CJMP requires a constructor. Only the platform factory can bind the native HUD.
    private common init()
    common func showScore(text: String): Unit
}

common class BoardView {
    common init(parent: HudView)
    common func redraw(): Unit
}

common class PreviewView {
    common init(parent: HudView, index: Int64)
    common func show(piece: Preview, label: String): Unit
}

class GameDisplay {
    let hud: HudView
    let board: BoardView
    let pieces: Array<PreviewView>

    init(parent: HudView) {
        hud = parent
        board = BoardView(parent)
        pieces = Array(PREVIEW_COUNT) { i => PreviewView(parent, i) }
    }

    func render(changes: ViewChanges, state: ViewState): Unit {
        if (changes.board) { board.redraw() }
        if (!changes.hud) { return }
        if (state.scoreChanged) { hud.showScore(state.scoreText) }
        for (i in 0..PREVIEW_COUNT) {
            let piece = state.previews[i]
            if (piece.changed) {
                let name = PIECE_NAMES[tileIndex(piece.kind)]
                pieces[i].show(piece, "Piece ${i + 1}, ${name}")
            }
        }
    }
}
