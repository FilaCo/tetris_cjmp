features {user.tetris.apple, os.ios}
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

func paintBoard(layout: BoardLayout, rect: CGRect, board: Array<UInt32>, highlighted: UInt32, skyline: UInt32) {
    fillRect(rect, Theme.field)
    Theme.grid.setFill()
    let dirty = BoardRect(rect.origin.x, rect.origin.y, rect.size.width, rect.size.height)
    drawBoard(canvas, layout, dirty, board, highlighted, skyline)
}

private func fillRect(rect: CGRect, color: UIColor) {
    color.setFill()
    UIRectFill(rect)
}
