package tetris

/**
 * Contents of a visible snapshot cell.
 */
public enum CellKind {
    | Empty | I | O | T | S | Z | J | L
}

/**
 * Reads a zero-based column from a packed snapshot row, starting at the left.
 */
@Frozen
public func cellAt(row: UInt32, col: Int64): CellKind {
    if (col < 0 || col >= WIDTH) { throw IndexOutOfBoundsException() }

    match (UInt8((row >> (CELL_BITS * col)) & CELL_MASK)) {
        case 0 => Empty
        case code where code == I_CODE => I
        case code where code == O_CODE => O
        case 3 => T
        case 4 => S
        case 5 => Z
        case code where code == J_CODE => J
        case _ => L
    }
}
