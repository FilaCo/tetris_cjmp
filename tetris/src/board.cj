package tetris

const HIDDEN_ROWS = 4
const WIDTH = 10
const HEIGHT = 20
const BOARD_ROWS = HEIGHT + HIDDEN_ROWS
const FULL_ROW = (1u16 << WIDTH) - 1

class Board {
    Board(private let rows: Array<UInt16>) {}

    init() {
        this(Array<UInt16>(BOARD_ROWS, repeat: 0))
    }

    func clear() { rows.fill(0) }

    func fits(mask: UInt16, row!: Int8, col!: Int8) {
        if (mask == 0) { return false }

        let leftCol = Int64(col)
        if (leftCol <= -MASK_SIDE || leftCol >= WIDTH) { return false }

        let topRow = Int64(row)
        for (dy in 0..MASK_SIDE) {
            let pieceRowBits = (mask >> (MASK_SIDE * dy)) & MASK_ROW_BITS
            // Empty rows of the 4×4 mask may lie outside the board.
            if (pieceRowBits == 0) { continue }

            let boardRow = topRow + dy
            if (boardRow < 0 || boardRow >= rows.size) { return false }

            var alignedBits = pieceRowBits
            if (leftCol < 0) {
                alignedBits = pieceRowBits >> -leftCol
                // Shifting back restores the row only if no occupied cell fell off the left edge.
                if ((alignedBits << -leftCol) != pieceRowBits) { return false }
            } else {
                alignedBits = pieceRowBits << leftCol
                if (alignedBits > FULL_ROW) { return false }
            }

            if ((rows[boardRow] & alignedBits) != 0) { return false }
        }
        true
    }

    func snapshot(into: Array<UInt16>, active!: ActivePiece = ActivePiece(PieceKind.EMPTY)) {
        if (into.size != HEIGHT) {
            throw IllegalArgumentException("expected into.size == ${HEIGHT}, got: ${into.size}")
        }

        // Overlay the falling piece on the copy so it cannot collide with itself on the next move.
        rows.copyTo(into, HIDDEN_ROWS, 0, HEIGHT)

        let activePieceMask = active.boardMask()
        let activePieceRow = Int64(active.row)
        let activePieceCol = Int64(active.col)
        for (dy in 0..MASK_SIDE) {
            let y = activePieceRow + dy - HIDDEN_ROWS
            if (y < 0 || y >= HEIGHT) {
                continue
            }

            into[y] |= alignedRow(activePieceMask, dy, activePieceCol)
        }
    }
}

private const func alignedRow(mask: UInt16, dy: Int64, col: Int64) {
    let bits = (mask >> (MASK_SIDE * dy)) & MASK_ROW_BITS
    if (col >= 0) { bits << col } else { bits >> (-col) }
}
