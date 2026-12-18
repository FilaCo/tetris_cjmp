@NonProduct
features {}
package tetris

import tetris.game.PREVIEW_COUNT
import tetris.ui.*

common class HudView {
    common func showScore(text: String): Unit

    /**
     * CJMP requires a common constructor. A private copy keeps native controls out of its signature.
     */
    private common init(source: HudView)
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
    init(hud: HudView) {
        this(hud, BoardView(hud), Array(PREVIEW_COUNT) { i => PreviewView(hud, i) })
    }

    func render(changes: ViewChanges, state: ViewState) {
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

    private GameDisplay(
        private let hud: HudView,
        private let board: BoardView,
        private let pieces: Array<PreviewView>
    ) {}
}
