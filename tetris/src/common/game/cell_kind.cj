@NonProduct
features {}
package tetris.game

/**
 * Contents of a visible snapshot cell.
 */
public enum CellKind {
    | Empty | I | O | T | S | Z | J | L
}

private let CELL_KINDS: Array<CellKind> = [Empty, I, O, T, S, Z, J, L]

/**
 * Reads a zero-based column from a packed snapshot row, starting at the left.
 */
public func cellAt(row: UInt32, col: Int64): CellKind {
    if (col < 0 || col >= WIDTH) { throw IndexOutOfBoundsException() }

    CELL_KINDS[Int64((row >> (CELL_BITS * col)) & CELL_MASK)]
}

@Frozen
func decodeCell(value: Byte) {
    CELL_KINDS[Int64(value)]
}
