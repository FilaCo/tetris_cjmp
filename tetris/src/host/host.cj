features {}
package tetris

import tetris.ui.*

class GameHUD {
    var score = ""
}

specific class HudView {
    private var boundHud: ?GameHUD
    private specific init() { boundHud = None }

    static func create(view: GameHUD): HudView {
        let adapter = HudView()
        adapter.boundHud = view
        adapter
    }

    prop hud: GameHUD { get() { boundHud.getOrThrow() } }

    specific func showScore(text: String): Unit { hud.score = text }
}

specific class BoardView {
    var redraws = 0
    specific init(parent: HudView) {}
    specific func redraw(): Unit { redraws++ }
}

specific class PreviewView {
    var caption = ""
    specific init(parent: HudView, index: Int64) {}
    specific func show(piece: Preview, label: String): Unit { caption = label }
}
