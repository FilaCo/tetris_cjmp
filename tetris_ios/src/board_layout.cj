package tetris_ios

import tetris.{WIDTH, HEIGHT}
import tetris_ios.foundation.{CGRect, UIView}

const SKYLINE_OFFSET = -1

private const SKYLINE_FRACTION = 0.2

struct BoardLayout {
    static func skylineHeight(width: Float64) {
        width / Float64(WIDTH) * SKYLINE_FRACTION
    }

    static func fitting(area: CGRect) {
        let cellSize = min(area.size.width / Float64(WIDTH), area.size.height / (Float64(HEIGHT) + SKYLINE_FRACTION))
        let x = area.origin.x + (area.size.width - Float64(WIDTH) * cellSize) / 2.0
        let y = area.origin.y + area.size.height - Float64(HEIGHT) * cellSize
        BoardLayout(cellSize: cellSize, x: x, y: y)
    }

    func rect(col!: Int64, row!: Int64, width!: Int64, height!: Int64) {
        box(
            x: x + Float64(col) * cellSize, y: y + Float64(row) * cellSize,
            width: Float64(width) * cellSize, height: Float64(height) * cellSize
        )
    }

    private const BoardLayout(let cellSize!: Float64, private let x!: Float64, private let y!: Float64) {}
}

/**
 * UIKit frame in points.
 */
func box(x!: Float64, y!: Float64, width!: Float64, height!: Float64) {
    var rect = CGRect()
    rect.origin.x = x
    rect.origin.y = y
    rect.size.width = width
    rect.size.height = height
    rect
}

func safeArea(view: UIView) {
    let inset = view.safeAreaInsets
    box(
        x: inset.left, y: inset.top,
        width: view.bounds.size.width - inset.left - inset.right,
        height: view.bounds.size.height - inset.top - inset.bottom
    )
}
