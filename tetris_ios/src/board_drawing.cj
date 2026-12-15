package tetris_ios

import tetris.{HEIGHT, WIDTH, cellAt}
import tetris_ios.foundation.{CGRect, UIColor, UIRectFill, UIRectFillUsingBlendMode, kCGBlendModeNormal}

func drawBoard(layout: BoardLayout, rect: CGRect, board: Array<UInt32>, highlighted: UInt32, skyline: UInt32) {
    fillRect(rect, Theme.field)
    Theme.grid.setFill()
    for (col in 1..WIDTH) {
        var line = layout.rect(col: col, row: 0, width: 1, height: HEIGHT)
        line.size.width = 0.5
        if (intersects(line, rect)) { UIRectFillUsingBlendMode(line, kCGBlendModeNormal) }
    }
    for (row in 1..HEIGHT) {
        var line = layout.rect(col: 0, row: row, width: WIDTH, height: 1)
        line.size.height = 0.5
        if (intersects(line, rect)) { UIRectFillUsingBlendMode(line, kCGBlendModeNormal) }
    }

    // The view clips row -1 to the bottom strip of each full-size tile.
    for (row in SKYLINE_OFFSET..HEIGHT) {
        let rowBits = if (row == SKYLINE_OFFSET) { skyline } else { board[row] }
        if (rowBits == 0) {
            continue
        }
        let rowHighlighted = row >= 0 && (highlighted & (1u32 << row)) != 0
        for (col in 0..WIDTH) {
            let tile = tileFor(cellAt(rowBits, col)) ?? continue

            let cell = layout.rect(col: col, row: row, width: 1, height: 1)
            if (!intersects(cell, rect)) { continue }
            if (rowHighlighted) {
                fillRect(cell, Theme.cream)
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
