features {}
package tetris

import tetris.ui.*

class HostContext <: ViewContext {}

specific class HudView {
    var score = ""
    specific init(context: ViewContext) {}
    specific func showScore(text: String): Unit { score = text }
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
