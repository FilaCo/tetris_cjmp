package tetris_ios

import tetris.{HEIGHT, WIDTH, cellAt}
import tetris_ios.foundation.{CGRect, UIColor, UIRectFill}

func drawBoard(layout: BoardLayout, rect: CGRect, board: Array<UInt32>, highlighted: UInt32) {
    fillRect(rect, UIColor.blackColor)

    for (row in 0..HEIGHT) {
        let rowBits = board[row]
        if (rowBits == 0) {
            continue
        }
        let rowHighlighted = (highlighted & (1u32 << row)) != 0
        for (col in 0..WIDTH) {
            let tile = tileFor(cellAt(rowBits, col)) ?? continue

            let cell = layout.rect(col: col, row: row, width: 1, height: 1)
            if (!intersects(cell, rect)) { continue }
            if (rowHighlighted) {
                fillRect(cell, UIColor.whiteColor)
            } else {
                tile.drawInRect(cell)
            }
        }
    }
}

private func fillRect(rect: CGRect, color: UIColor) {
    color.setFill()
    UIRectFill(rect)
}

private func intersects(a: CGRect, b: CGRect) {
    a.origin.x < b.origin.x + b.size.width &&
        a.origin.x + a.size.width > b.origin.x &&
        a.origin.y < b.origin.y + b.size.height &&
        a.origin.y + a.size.height > b.origin.y
}
