features {os.ios}
package tetris

import tetris.ui.*
import tetris.foundation.{CGRect, UIColor, UIRectFill, UIRectFillUsingBlendMode, kCGBlendModeNormal}

private let canvas = BoardCanvas(
    { line => UIRectFillUsingBlendMode(cgRect(line), kCGBlendModeNormal) },
    { cell, kind, highlighted =>
        if (highlighted) {
            fillRect(cgRect(cell), Theme.cream)
        } else {
            tileFor(kind)?.drawInRect(cgRect(cell))
        }
    }
)

func paintBoard(layout: BoardLayout, rect: CGRect, board: BoardRenderer) {
    fillRect(rect, Theme.field)
    Theme.grid.setFill()
    let dirty = BoardRect(rect.origin.x, rect.origin.y, rect.size.width, rect.size.height)
    board.draw(canvas, layout, dirty)
}

private func fillRect(rect: CGRect, color: UIColor) {
    color.setFill()
    UIRectFill(rect)
}
