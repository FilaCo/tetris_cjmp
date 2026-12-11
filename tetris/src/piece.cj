package tetris

private const ROTATION_BITS = 2
const TETROMINO_COUNT = 7
const FIRST_PIECE_KEY = 0b001_00u8
const PLAYABLE_KEY_COUNT = TETROMINO_COUNT << ROTATION_BITS
const PIECE_KEY_COUNT = (TETROMINO_COUNT + 1) << ROTATION_BITS

const MASK_SIDE = 4
const MASK_ROW_BITS = 0b1111u16

struct PieceKind {
    static const EMPTY = PieceKind(0)

    const PieceKind(
        /**
         * rotation: bits 0-1
         * tetromino: bits 2-4
         */
        let packed: Byte,
    ) {}

    const init(tetromino!: Byte = TETROMINO_EMPTY, rotation!: Byte = ROTATION_LEFT) {
        this((tetromino << ROTATION_BITS) | rotation)
    }

    private static const ROTATION_MASK = 0b11u8
    private static const ROTATION_LEFT = 0b00u8
    private static const ROTATION_UP = 0b01u8
    private static const ROTATION_RIGHT = 0b10u8
    private static const ROTATION_DOWN = 0b11u8

    private static const TETROMINO_MASK = 0b111_00u8
    private static const TETROMINO_EMPTY = 0b000_00u8
    private static const TETROMINO_I = 0b001_00u8
    private static const TETROMINO_O = 0b010_00u8
    private static const TETROMINO_T = 0b011_00u8
    private static const TETROMINO_S = 0b100_00u8
    private static const TETROMINO_Z = 0b101_00u8
    private static const TETROMINO_J = 0b110_00u8
    private static const TETROMINO_L = 0b111_00u8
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
     * J (left)
     * .#..
     * .#..
     * ##..
     * ....
     */
    0b0000_0011_0010_0010,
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
    /**
     * L (down)
     * ..#.
     * ###.
     * ....
     * ....
     */
    0b0000_0000_0111_0100,
]

struct ActivePiece {
    const ActivePiece(let kind: PieceKind, let row!: Int8 = 0, var col!: Int8 = 0) {}

    func boardMask() {
        let index = Int64(kind.packed)
        if (index < MASKS.size) { MASKS[index] } else { 0u16 }
    }
}
