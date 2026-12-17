@NonProduct
features {}
package tetris.game

import std.random.Random
import std.unittest.*
import std.unittest.testmacro.*

const BENCH_SEED = 42u64
const BENCH_SAMPLE_COUNT = 4096

private const MASK_ROW_BITS = 0b1111u16
private const TOP_LEFT_BIT = 0b1000_0000_0000_0000u16
private const EDGE_OVERHANG = MASK_SIDE - 1

/**
 * Exercise fully off-board origins and two positions beyond the far edge.
 */
private let testColumns = -MASK_SIDE..(WIDTH + 2)
private let testRows = -MASK_SIDE..(BOARD_ROWS + 2)

private struct Placement {
    const Placement(let original!: UInt16, let aligned!: UInt16, let row!: Int8, let col!: Int8) {}
}

@Test
private class BoardTest {
    init() { this(Array<UInt32>(HEIGHT, repeat: 0), 0) }

    private static let rng = Random(BENCH_SEED)
    private static let empty = Array<UInt32>(BOARD_ROWS, repeat: 0)
    private static let occupied = Array<UInt32>(BOARD_ROWS, { row =>
        if (row < BOARD_ROWS / 2) { 0u32 } else { rng.nextUInt32(FULL_ROW + 1) }
    })
    private static let emptyBoard = Board(empty)
    private static let occupiedBoard = Board(occupied)

    /**
     * Precompute both masks so collision timings exclude lookup and use identical placements.
     */
    private static let queries = Array<Placement>(BENCH_SAMPLE_COUNT, { _ =>
        let key = rng.nextUInt8(Byte(PLAYABLE_KEY_COUNT)) + FIRST_PIECE_KEY
        let row = sampleCoordinate(rng, first: -EDGE_OVERHANG, last: BOARD_ROWS + EDGE_OVERHANG - 1)
        let col = sampleCoordinate(rng, first: -EDGE_OVERHANG, last: WIDTH + 1)
        let piece = ActivePiece(PieceKind(key))
        Placement(original: matchedMask(piece.kind.packed), aligned: piece.boardMask(), row: row, col: col)
    })
    private static let pieces = Array<ActivePiece>(BENCH_SAMPLE_COUNT, { _ =>
        let key = rng.nextUInt8(Byte(PLAYABLE_KEY_COUNT)) + FIRST_PIECE_KEY
        ActivePiece(PieceKind(key),
            row: sampleCoordinate(rng, first: 0, last: BOARD_ROWS - MASK_SIDE),
            col: sampleCoordinate(rng, first: 0, last: WIDTH - MASK_SIDE))
    })

    private BoardTest(private let output: Array<UInt32>, private var checksum: Int64) {}

    @TestCase
    private func decodesSnapshotCellsFromLeftToRight() {
        // arrange
        let row = 0o1076543210u32

        // act
        let cells = Array<CellKind>(WIDTH, { col => cellAt(row, col) })

        // assert
        let labels = cells.map { cell =>
            match (cell) {
                case Empty => "."
                case I => "I"
                case O => "O"
                case T => "T"
                case S => "S"
                case Z => "Z"
                case J => "J"
                case L => "L"
            }
        }
        @Expect(".IOTSZJL.I", String.join(labels))
    }

    @TestCase
    private func rejectsInvalidCellCode() {
        // arrange
        let invalid = 8u8

        // act
        let decode = { => decodeCell(invalid) }

        // assert
        @ExpectThrows[IndexOutOfBoundsException](decode())
    }

    @TestCase[filled in [false, true], key in 0..PIECE_KEY_COUNT, col in testColumns, row in testRows]
    private func collisionLayoutsAgree(filled: Bool, key: Int64, col: Int64, row: Int64) {
        // arrange
        let rows = if (filled) { occupied } else { empty }
        let board = Board(rows)
        let piece = ActivePiece(PieceKind(Byte(key)), row: Int8(row), col: Int8(col))

        // act
        let expected = pieceFits(rows, matchedMask(piece.kind.packed), row: piece.row, col: piece.col)
        let actual = board.fits(piece.boardMask(), row: piece.row, col: piece.col)

        // assert
        @Expect(expected, actual)
    }

    @TestCase[filled in [false, true], key in 0..PIECE_KEY_COUNT, col in testColumns, row in testRows]
    private func snapshotLayoutsAgree(filled: Bool, key: Int64, col: Int64, row: Int64) {
        // arrange
        let rows = if (filled) { occupied } else { empty }
        let board = Board(rows)
        let piece = ActivePiece(PieceKind(Byte(key)), row: Int8(row), col: Int8(col))
        let expected = Array<UInt32>(HEIGHT, repeat: 0)

        // act
        snapshotOriginal(rows, piece, into: expected)
        board.snapshot(output, active: piece)

        // assert
        @Expect(expected, output)
    }

    private func fitsCell(board: Array<UInt32>) {
        var total = 0
        for (q in queries) {
            if (pieceFits(board, q.original, row: q.row, col: q.col)) {
                total++
            }
        }
        checksum = total
    }

    @Bench
    private func fitsCellEmpty() { fitsCell(empty) }

    @Bench
    private func fitsCellOccupied() { fitsCell(occupied) }

    private func fitsRow(board: Board) {
        var total = 0
        for (q in queries) {
            if (board.fits(q.aligned, row: q.row, col: q.col)) {
                total++
            }
        }
        checksum = total
    }

    @Bench
    private func fitsRowEmpty() { fitsRow(emptyBoard) }

    @Bench
    private func fitsRowOccupied() { fitsRow(occupiedBoard) }

    @Bench
    private func snapshotBoardBatch() {
        var total = 0
        for (i in 0..pieces.size) {
            occupiedBoard.snapshot(output, active: pieces[i])
            total += Int64(output[i % output.size])
        }
        checksum = total
    }

    @Bench
    private func snapshotOriginalBatch() {
        var total = 0
        for (i in 0..pieces.size) {
            snapshotOriginal(occupied, pieces[i], into: output)
            total += Int64(output[i % output.size])
        }
        checksum = total
    }
}

@Test
private class BoardCompactionTest {
    @TestCase
    private func clearingBottomRowBringsSkylineIntoView() {
        // arrange
        let rows = Array<UInt32>(BOARD_ROWS, repeat: 0)
        rows[SKYLINE_ROW] = 0o23
        rows[BOARD_ROWS - 1] = 0o2222220000
        let board = Board(rows)
        let output = Array<UInt32>(HEIGHT, repeat: 0)

        // act
        let full = board.lock(ActivePiece(PieceKind(tetromino: I_CODE), row: Int8(BOARD_ROWS - 2)))
        let count = board.compact(full)
        board.snapshot(output)

        // assert
        @Expect(1u64 << (BOARD_ROWS - 1), full)
        @Expect(1, count)
        @Expect(0o23, output[0])
        @Expect(0, board.skyline(ActivePiece(PieceKind.EMPTY)))
    }

    @TestCase
    private func compactSeparatedRowsPreservesCellKinds() {
        // arrange
        let rows = Array<UInt32>(BOARD_ROWS, repeat: 0)
        rows[BOARD_ROWS - 4] = 3
        rows[BOARD_ROWS - 3] = FULL_ROW
        rows[BOARD_ROWS - 2] = 5
        rows[BOARD_ROWS - 1] = FULL_ROW
        let board = Board(rows)

        // act
        board.compact(0b101u64 << (BOARD_ROWS - 3))

        // assert
        @Expect(5, rows[BOARD_ROWS - 1])
        @Expect(3, rows[BOARD_ROWS - 2])
        @Expect(0, rows[BOARD_ROWS - 3])
    }
}

private func sampleCoordinate(rng: Random, first!: Int64, last!: Int64) {
    Int8(first + Int64(rng.nextUInt8(Byte(last - first + 1))))
}

private func pieceFits(rows: Array<UInt32>, mask: UInt16, row!: Int8, col!: Int8) {
    if (mask == 0) {
        return false
    }

    let baseRow = Int64(row)
    let baseCol = Int64(col)

    for (dy in 0..MASK_SIDE) {
        for (dx in 0..MASK_SIDE) {
            let cell_bit = TOP_LEFT_BIT >> (dy * MASK_SIDE + dx)
            if ((mask & cell_bit) == 0) {
                continue
            }

            let r = baseRow + dy
            let c = baseCol + dx

            if (r < 0 || r >= rows.size || c < 0 || c >= WIDTH) {
                return false
            }

            if ((rows[r] & (CELL_MASK << (CELL_BITS * c))) != 0) {
                return false
            }
        }
    }

    return true
}

private const func reverse4(nibble: UInt16): UInt16 {
    match (nibble & MASK_ROW_BITS) {
        case 0b0000 => 0b0000
        case 0b0001 => 0b1000
        case 0b0010 => 0b0100
        case 0b0011 => 0b1100
        case 0b0100 => 0b0010
        case 0b0101 => 0b1010
        case 0b0110 => 0b0110
        case 0b0111 => 0b1110
        case 0b1000 => 0b0001
        case 0b1001 => 0b1001
        case 0b1010 => 0b0101
        case 0b1011 => 0b1101
        case 0b1100 => 0b0011
        case 0b1101 => 0b1011
        case 0b1110 => 0b0111
        case 0b1111 => 0b1111
        case _ => 0
    }
}

private func snapshotOriginal(rows: Array<UInt32>, piece: ActivePiece, into!: Array<UInt32>) {
    if (into.size != HEIGHT) {
        throw IllegalArgumentException("Expected ${HEIGHT} rows")
    }
    rows.copyTo(into, HIDDEN_ROWS, 0, HEIGHT)
    let mask = matchedMask(piece.kind.packed)
    let col = Int64(piece.col)
    for (dy in 0..MASK_SIDE) {
        let y = Int64(piece.row) + dy - HIDDEN_ROWS
        if (y < 0 || y >= HEIGHT) { continue }
        let bits = reverse4(mask >> ((MASK_SIDE - 1 - dy) * MASK_SIDE))
        for (dx in 0..MASK_SIDE) {
            let x = col + dx
            if (x >= 0 && x < WIDTH && (bits & (1u16 << dx)) != 0) {
                into[y] |= UInt32(piece.kind.packed >> ROTATION_BITS) << (CELL_BITS * x)
            }
        }
    }
}
