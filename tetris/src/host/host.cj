features {}
package tetris

import tetris.game.PREVIEW_COUNT
import tetris.ui.*

class GameHUD {
    var redraws = 0
    var score = ""
    let captions = Array(PREVIEW_COUNT, { _ => "" })
}

specific class HudView {
    static func create(view: GameHUD) {
        let adapter = HudView()
        adapter.boundHud = view
        adapter
    }

    prop hud: GameHUD { get() { boundHud.getOrThrow() } }

    specific func showScore(text: String): Unit { hud.score = text }

    private var boundHud: ?GameHUD

    private specific init() { boundHud = None }
}

specific class BoardView {
    specific init(parent: HudView) { hud = parent.hud }

    specific func redraw(): Unit { hud.redraws++ }

    private let hud: GameHUD
}

specific class PreviewView {
    specific init(parent: HudView, index: Int64) {
        hud = parent.hud
        position = index
    }

    specific func show(piece: Preview, label: String): Unit { hud.captions[position] = label }

    private let hud: GameHUD
    private let position: Int64
}
