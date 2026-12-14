package tetris

/**
 * Number of columns in a visible snapshot row.
 */
public const WIDTH: Int64 = 10

/**
 * Number of visible rows required by GameSession.snapshot.
 */
public const HEIGHT: Int64 = 20

const HIDDEN_ROWS = 4
const BOARD_ROWS = HEIGHT + HIDDEN_ROWS

const CELL_BITS = 3
const CELL_MASK = 0b111u32
const FULL_ROW = (1u32 << (WIDTH * CELL_BITS)) - 1

private const CELL_LOW_BITS = FULL_ROW / CELL_MASK

class Board {
    Board(private let rows: Array<UInt32>) {}

    init() { this(Array<UInt32>(BOARD_ROWS, repeat: 0)) }

    func clear() { rows.fill(0) }

    func fits(mask: UInt16, row!: Int8, col!: Int8) {
        if (mask == 0) { return false }

        for (dy in 0..MASK_SIDE) {
            let bits = packedRow(mask, dy, CELL_MASK)
            if (bits == 0) { continue }

            let y = Int64(row) + dy
            let x = Int64(col)
            if (y < 0 || y >= BOARD_ROWS || x <= -MASK_SIDE || x >= WIDTH) {
                return false
            }
            if (x < 0 && (bits & ((1u32 << (-CELL_BITS * x)) - 1)) != 0) {
                return false
            }
            if (x >= 0 && bits > (FULL_ROW >> (CELL_BITS * x))) {
                return false
            }
            if ((rows[y] & aligned(bits, x)) != 0) { return false }
        }
        true
    }

    func lock(piece: ActivePiece) {
        overlay(rows, 0, piece)

        var full = 0u32
        for (y in 0..BOARD_ROWS) {
            let bits = rows[y]
            if (((bits | (bits >> 1) | (bits >> 2)) & CELL_LOW_BITS) == CELL_LOW_BITS) {
                full |= 1u32 << y
            }
        }
        full
    }

    func compact(full: UInt32) {
        var dest = BOARD_ROWS
        for (i in 0..BOARD_ROWS) {
            let y = BOARD_ROWS - 1 - i
            if ((full & (1u32 << y)) == 0) {
                dest--
                rows[dest] = rows[y]
            }
        }

        for (i in 0..dest) {
            rows[i] = 0
        }
    }

    func snapshot(into: Array<UInt32>, active!: ActivePiece = ActivePiece(PieceKind.EMPTY)) {
        if (into.size != HEIGHT) {
            throw IllegalArgumentException("expected ${HEIGHT} rows")
        }

        rows.copyTo(into, HIDDEN_ROWS, 0, HEIGHT)
        overlay(into, HIDDEN_ROWS, active)
    }

    private func overlay(output: Array<UInt32>, offset: Int64, piece: ActivePiece) {
        for (dy in 0..MASK_SIDE) {
            let y = Int64(piece.row) + dy - offset
            if (y < 0 || y >= output.size || piece.col >= Int8(WIDTH) || Int64(piece.col) <= -MASK_SIDE) {
                continue
            }
            let bits = packedRow(piece.boardMask(), dy, UInt32(piece.kind.packed >> ROTATION_BITS))
            output[y] |= aligned(bits, Int64(piece.col)) & FULL_ROW
        }
    }
}

/**
 * Expands the occupied cells of a piece row into packed cell codes.
 */
private func packedRow(mask: UInt16, dy: Int64, code: UInt32) {
    var result = 0u32
    for (dx in 0..MASK_SIDE) {
        if ((mask & (1u16 << (MASK_SIDE * dy + dx))) != 0) {
            result |= code << (CELL_BITS * dx)
        }
    }
    result
}

private const func aligned(bits: UInt32, col: Int64) {
    if (col < 0) { bits >> (-CELL_BITS * col) } else { bits << (CELL_BITS * col) }
}
