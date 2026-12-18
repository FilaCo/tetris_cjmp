features {}
package tetris

import tetris.game.PREVIEW_COUNT
import tetris.ui.*

class GameHUD {
    let updates = DisplayUpdates()
    let hudView: HudView

    init() { hudView = HudView(updates) }
}

specific class HudView {
    HudView(let updates: DisplayUpdates) {}

    specific func showScore(text: String): Unit { updates.score = text }

    private specific init(source: HudView) { this(source.updates) }
}

class DisplayUpdates {
    var redraws = 0
    var score = ""
    let captions = Array(PREVIEW_COUNT, { _ => "" })
}

specific class BoardView {
    specific init(parent: HudView) { this(parent.updates) }

    specific func redraw(): Unit { updates.redraws++ }

    private BoardView(private let updates: DisplayUpdates) {}
}

specific class PreviewView {
    specific init(parent: HudView, index: Int64) { this(parent.updates.captions, index) }

    specific func show(piece: Preview, label: String): Unit { captions[position] = label }

    private PreviewView(private let captions: Array<String>, private let position: Int64) {}
}
