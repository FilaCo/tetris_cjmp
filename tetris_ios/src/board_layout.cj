package tetris_ios

import tetris.{WIDTH, HEIGHT}
import tetris_ios.foundation.CGRect

struct BoardLayout {
    static func fitting(area: CGRect) {
        let cellSize = min(area.size.width / Float64(WIDTH), area.size.height / Float64(HEIGHT))
        let x = area.origin.x + (area.size.width - Float64(WIDTH) * cellSize) / 2.0
        let y = area.origin.y + (area.size.height - Float64(HEIGHT) * cellSize) / 2.0
        BoardLayout(cellSize: cellSize, x: x, y: y)
    }

    func rect(col!: Int64, row!: Int64, width!: Int64, height!: Int64) {
        var result = CGRect()
        result.origin.x = x + Float64(col) * cellSize
        result.origin.y = y + Float64(row) * cellSize
        result.size.width = Float64(width) * cellSize
        result.size.height = Float64(height) * cellSize
        result
    }

    private const BoardLayout(let cellSize!: Float64, private let x!: Float64, private let y!: Float64) {}
}
