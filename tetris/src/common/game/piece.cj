@NonProduct
features {}
package tetris.game

const ROTATION_BITS = 2
const ROTATION_MASK = 0b11u8

const I_CODE = 1u8
const O_CODE = 2u8
const TETROMINO_COUNT = 7

const FIRST_PIECE_KEY = 0b001_00u8
const PLAYABLE_KEY_COUNT = TETROMINO_COUNT << ROTATION_BITS
const PIECE_KEY_COUNT = (TETROMINO_COUNT + 1) << ROTATION_BITS

const MASK_SIDE = 4

/**
 * SRS offsets for J, L, S, T and Z. Each orientation lists clockwise then
 * counterclockwise offsets, with positive x to the right and positive y up.
 */
let COMMON_KICKS: Array<Array<(Int8, Int8)>> = [
    [(0, 0), (-1, 0), (-1, 1), (0, -2), (-1, -2)],
    [(0, 0), (1, 0), (1, 1), (0, -2), (1, -2)],
    [(0, 0), (1, 0), (1, -1), (0, 2), (1, 2)],
    [(0, 0), (1, 0), (1, -1), (0, 2), (1, 2)],
    [(0, 0), (1, 0), (1, 1), (0, -2), (1, -2)],
    [(0, 0), (-1, 0), (-1, 1), (0, -2), (-1, -2)],
    [(0, 0), (-1, 0), (-1, -1), (0, 2), (-1, 2)],
    [(0, 0), (-1, 0), (-1, -1), (0, 2), (-1, 2)],
]

/**
 * I-piece offsets in the same orientation and direction order as COMMON_KICKS.
 */
let I_KICKS: Array<Array<(Int8, Int8)>> = [
    [(0, 0), (-2, 0), (1, 0), (-2, -1), (1, 2)],
    [(0, 0), (-1, 0), (2, 0), (-1, 2), (2, -1)],
    [(0, 0), (-1, 0), (2, 0), (-1, 2), (2, -1)],
    [(0, 0), (2, 0), (-1, 0), (2, 1), (-1, -2)],
    [(0, 0), (2, 0), (-1, 0), (2, 1), (-1, -2)],
    [(0, 0), (1, 0), (-2, 0), (1, -2), (-2, 1)],
    [(0, 0), (1, 0), (-2, 0), (1, -2), (-2, 1)],
    [(0, 0), (-2, 0), (1, 0), (-2, -1), (1, 2)],
]

struct PieceKind {
    static let EMPTY = PieceKind(0)

    PieceKind(
        /**
         * rotation: bits 0-1
         * tetromino: bits 2-4
         */
        let packed: Byte,
    ) {}

    init(tetromino!: Byte = 0, rotation!: Byte = 0) {
        this((tetromino << ROTATION_BITS) | rotation)
    }

    prop cellCode: Byte { get() { packed >> ROTATION_BITS } }
}

/**
 * Four entries per kind let the packed key index the table even when rotations look identical.
 * Cell (row, col) occupies bit (4 * row + col) so each row aligns with the board in one shift.
 */
private let MASKS: Array<UInt16> = [
    0b0000_0000_0000_0000,
    0b0000_0000_0000_0000,
    0b0000_0000_0000_0000,
    0b0000_0000_0000_0000,

    /**
     * I (left)
     * ....
     * ####
     * ....
     * ....
     */
    0b0000_0000_1111_0000,
    /**
     * I (up)
     * ..#.
     * ..#.
     * ..#.
     * ..#.
     */
    0b0100_0100_0100_0100,
    /**
     * I (right)
     * ....
     * ....
     * ####
     * ....
     */
    0b0000_1111_0000_0000,
    /**
     * I (down)
     * .#..
     * .#..
     * .#..
     * .#..
     */
    0b0010_0010_0010_0010,

    /**
     * O (left)
     * ....
     * .##.
     * .##.
     * ....
     */
    0b0000_0110_0110_0000,
    /**
     * O (up)
     * ....
     * .##.
     * .##.
     * ....
     */
    0b0000_0110_0110_0000,
    /**
     * O (right)
     * ....
     * .##.
     * .##.
     * ....
     */
    0b0000_0110_0110_0000,
    /**
     * O (down)
     * ....
     * .##.
     * .##.
     * ....
     */
    0b0000_0110_0110_0000,

    /**
     * T (left)
     * .#..
     * ###.
     * ....
     * ....
     */
    0b0000_0000_0111_0010,
    /**
     * T (up)
     * .#..
     * .##.
     * .#..
     * ....
     */
    0b0000_0010_0110_0010,
    /**
     * T (right)
     * ....
     * ###.
     * .#..
     * ....
     */
    0b0000_0010_0111_0000,
    /**
     * T (down)
     * .#..
     * ##..
     * .#..
     * ....
     */
    0b0000_0010_0011_0010,

    /**
     * S (left)
     * .##.
     * ##..
     * ....
     * ....
     */
    0b0000_0000_0011_0110,
    /**
     * S (up)
     * .#..
     * .##.
     * ..#.
     * ....
     */
    0b0000_0100_0110_0010,
    /**
     * S (right)
     * ....
     * .##.
     * ##..
     * ....
     */
    0b0000_0011_0110_0000,
    /**
     * S (down)
     * #...
     * ##..
     * .#..
     * ....
     */
    0b0000_0010_0011_0001,

    /**
     * Z (left)
     * ##..
     * .##.
     * ....
     * ....
     */
    0b0000_0000_0110_0011,
    /**
     * Z (up)
     * ..#.
     * .##.
     * .#..
     * ....
     */
    0b0000_0010_0110_0100,
    /**
     * Z (right)
     * ....
     * ##..
     * .##.
     * ....
     */
    0b0000_0110_0011_0000,
    /**
     * Z (down)
     * .#..
     * ##..
     * #...
     * ....
     */
    0b0000_0001_0011_0010,

    /**
     * J (up)
     * #...
     * ###.
     * ....
     * ....
     */
    0b0000_0000_0111_0001,
    /**
     * J (right)
     * .##.
     * .#..
     * .#..
     * ....
     */
    0b0000_0010_0010_0110,
    /**
     * J (down)
     * ....
     * ###.
     * ..#.
     * ....
     */
    0b0000_0100_0111_0000,
    /**
     * J (left)
     * .#..
     * .#..
     * ##..
     * ....
     */
    0b0000_0011_0010_0010,

    /**
     * L (down)
     * ..#.
     * ###.
     * ....
     * ....
     */
    0b0000_0000_0111_0100,
    /**
     * L (left)
     * .#..
     * .#..
     * .##.
     * ....
     */
    0b0000_0110_0010_0010,
    /**
     * L (up)
     * ....
     * ###.
     * #...
     * ....
     */
    0b0000_0001_0111_0000,
    /**
     * L (right)
     * ##..
     * .#..
     * .#..
     * ....
     */
    0b0000_0010_0010_0011,
]

struct ActivePiece {
    ActivePiece(let kind: PieceKind, let row!: Int8 = 0, let col!: Int8 = 0) {}

    func reachesRow(first: Int64) {
        let dy = first - Int64(row)
        if (dy <= 0) { return true }
        if (dy >= MASK_SIDE) { return false }
        (boardMask() >> (dy * MASK_SIDE)) != 0
    }

    func boardMask() {
        let index = Int64(kind.packed)
        if (index < MASKS.size) { MASKS[index] } else { 0u16 }
    }
}
