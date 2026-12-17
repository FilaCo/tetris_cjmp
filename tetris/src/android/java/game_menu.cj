features {user.tetris.android, os.android}
package tetris

import tetris.ui.*

/**
 * Android IDs identify positions in the currently displayed menu.
 */
class AndroidMenu {
    private var buttons: Array<MenuButton> = []
    private let firstId = 2i32

    func action(id: Int32): ?MenuAction {
        let index = Int64(id - firstId)
        if (index < 0 || index >= buttons.size) { return None }
        buttons[index].action
    }

    func show(parent: GameView, ui: AndroidControls, model: GameViewModel) {
        let content = menuContent(model.screen, model.settings, model.game.score) ?? return;
        buttons = content.buttons
        let card = ui.menu(parent, content.title, content.overlay)
        if (content.title.isEmpty()) { ui.logo(card) }
        if (!content.detail.isEmpty()) {
            ui.label(card, content.detail, if (content.result) { 22 } else { 17 })
        }
        for (i in 0..buttons.size) {
            let item = buttons[i]
            ui.control(card, item.title, color(item.color), parent, firstId + Int32(i))
        }
    }
}
