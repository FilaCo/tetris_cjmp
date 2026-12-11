package tetris

import std.random.Random
import std.unittest.*
import std.unittest.testmacro.*

const BENCH_SEED = 42u64
const BENCH_SAMPLE_COUNT = 4096
private const TOP_LEFT_BIT = 0b1000_0000_0000_0000u16
private const EDGE_OVERHANG = MASK_SIDE - 1
/**
 * Exercise fully off-board origins and two positions beyond the far edge.
 */
private let testColumns = -MASK_SIDE..(WIDTH + 2)
private let testRows = -MASK_SIDE..(BOARD_ROWS + 2)

private func sampleCoordinate(rng: Random, first: Int64, last: Int64) {
    Int8(first + Int64(rng.nextUInt8(Byte(last - first + 1))))
}

private func pieceFits(rows: Array<UInt16>, mask: UInt16, row!: Int8, col!: Int8) {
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

            if ((rows[r] & (1 << c)) != 0) {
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

private func snapshotOriginal(rows: Array<UInt16>, piece: ActivePiece, into: Array<UInt16>) {
    if (into.size != HEIGHT) { throw IllegalArgumentException("Expected ${HEIGHT} rows") }
    rows.copyTo(into, HIDDEN_ROWS, 0, HEIGHT)
    let mask = matchedMask(piece.kind.packed)
    let col = Int64(piece.col)
    for (dy in 0..MASK_SIDE) {
        let y = Int64(piece.row) + dy - HIDDEN_ROWS
        if (y < 0 || y >= HEIGHT) { continue }
        let bits = reverse4(mask >> ((MASK_SIDE - 1 - dy) * MASK_SIDE))
        into[y] |= if (col >= 0) { bits << col } else { bits >> -col }
    }
}

private struct Placement {
    const Placement(let original: UInt16, let aligned: UInt16, let row: Int8, let col: Int8) {}
}

@Test
private class BoardBench {
    private static let rng = Random(BENCH_SEED)
    private static let empty = Array<UInt16>(BOARD_ROWS, repeat: 0)
    private static let occupied = Array<UInt16>(BOARD_ROWS, { row =>
        if (row < BOARD_ROWS / 2) { 0u16 } else { UInt16(rng.nextUInt32(UInt32(FULL_ROW) + 1)) }
    })
    private static let emptyBoard = Board(empty)
    private static let occupiedBoard = Board(occupied)
    /**
     * Precompute both masks so collision timings exclude lookup and use identical placements.
     */
    private static let queries = Array<Placement>(BENCH_SAMPLE_COUNT, { _ =>
        let key = rng.nextUInt8(Byte(PLAYABLE_KEY_COUNT)) + FIRST_PIECE_KEY
        let row = sampleCoordinate(rng, -EDGE_OVERHANG, BOARD_ROWS + EDGE_OVERHANG - 1)
        let col = sampleCoordinate(rng, -EDGE_OVERHANG, WIDTH + 1)
        let piece = ActivePiece(PieceKind(key))
        Placement(matchedMask(piece.kind.packed), piece.boardMask(), row, col)
    })
    private static let pieces = Array<ActivePiece>(BENCH_SAMPLE_COUNT, { _ =>
        let key = rng.nextUInt8(Byte(PLAYABLE_KEY_COUNT)) + FIRST_PIECE_KEY
        ActivePiece(PieceKind(key),
            row: sampleCoordinate(rng, 0, BOARD_ROWS - MASK_SIDE),
            col: sampleCoordinate(rng, 0, WIDTH - MASK_SIDE))
    })
    private BoardBench(private let output: Array<UInt16>, private var checksum: Int64) {}

    init() { this(Array<UInt16>(HEIGHT, repeat: 0), 0) }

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
        @Assert(actual, expected)
    }

    @TestCase[filled in [false, true], key in 0..PIECE_KEY_COUNT, col in testColumns, row in testRows]
    private func snapshotLayoutsAgree(filled: Bool, key: Int64, col: Int64, row: Int64) {
        // arrange
        let rows = if (filled) { occupied } else { empty }
        let board = Board(rows)
        let piece = ActivePiece(PieceKind(Byte(key)), row: Int8(row), col: Int8(col))
        let expected = Array<UInt16>(HEIGHT, repeat: 0)

        // act
        snapshotOriginal(rows, piece, expected)
        board.snapshot(output, active: piece)

        // assert
        @Assert(output, expected)
    }

    private func fitsCell(board: Array<UInt16>) {
        var total = 0
        for (q in queries) {
            if (pieceFits(board, q.original, row: q.row, col: q.col)) { total++ }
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
            if (board.fits(q.aligned, row: q.row, col: q.col)) { total++ }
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
            snapshotOriginal(occupied, pieces[i], output)
            total += Int64(output[i % output.size])
        }
        checksum = total
    }
}
