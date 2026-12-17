@NonProduct
features {}
package tetris.ui

import tetris.game.*

/**
 * Logical row above the visible field.
 */
public const SKYLINE_OFFSET: Int64 = -1

private const SKYLINE_FRACTION = 0.2

/**
 * Fits square cells into a view, centred horizontally and aligned to the bottom.
 */
public struct BoardLayout {
    /**
     * Extra height for the partially visible row above the field.
     */
    public static func skylineHeight(width: Float64): Float64 {
        width / Float64(WIDTH) * SKYLINE_FRACTION
    }

    /**
     * Side length in the native view's coordinate system.
     */
    public let cellSize: Float64

    /**
     * Fits the field and the skyline into the available bounds.
     */
    public init(left: Float64, top: Float64, width: Float64, height: Float64) {
        let cellSize = smaller(width / Float64(WIDTH), height / (Float64(HEIGHT) + SKYLINE_FRACTION))
        let x = left + (width - Float64(WIDTH) * cellSize) / 2.0
        let y = top + height - Float64(HEIGHT) * cellSize
        this.cellSize = cellSize
        this.x = x
        this.y = y
    }

    /**
     * Converts a cell range to view coordinates.
     */
    @Frozen
    public func rect(col!: Int64, row!: Int64, width!: Int64, height!: Int64): BoardRect {
        BoardRect(
            columnX(col), y + Float64(row) * cellSize,
            Float64(width) * cellSize, Float64(height) * cellSize
        )
    }

    @Frozen
    func columnX(col: Int64) { x + Float64(col) * cellSize }

    private let x: Float64
    private let y: Float64
}
