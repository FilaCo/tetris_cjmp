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
    static func create(view: GameHUD) { HudView(view) }

    prop hud: GameHUD { get() { boundHud.getOrThrow() } }

    specific func showScore(text: String): Unit { hud.score = text }

    private HudView(private let boundHud: ?GameHUD) {}

    private specific init() { this(None) }
}

specific class BoardView {
    specific init(parent: HudView) { this(parent.hud) }

    specific func redraw(): Unit { hud.redraws++ }

    private BoardView(private let hud: GameHUD) {}
}

specific class PreviewView {
    specific init(parent: HudView, index: Int64) { this(parent.hud, index) }

    specific func show(piece: Preview, label: String): Unit { hud.captions[position] = label }

    private PreviewView(private let hud: GameHUD, private let position: Int64) {}
}
