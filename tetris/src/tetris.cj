package tetris

import std.random.Random

struct PieceKind {
    static const EMPTY = PieceKind(0)

    const PieceKind(
        /**
         * rotation: bits 0-1
         * tetromino: bits 2-4
         */
        var packed: Byte,
    ) {}

    const init(tetromino!: Byte = TETROMINO_EMPTY, rotation!: Byte = ROTATION_LEFT) {
        this((tetromino << 2) | rotation)
    }

    const func isEmpty(): Bool {
        (packed & TETROMINO_MASK) == TETROMINO_EMPTY
    }

    const func isI(): Bool {
        (packed & TETROMINO_MASK) == TETROMINO_I
    }

    const func isO(): Bool {
        (packed & TETROMINO_MASK) == TETROMINO_O
    }

    const func isT(): Bool {
        (packed & TETROMINO_MASK) == TETROMINO_T
    }

    const func isS(): Bool {
        (packed & TETROMINO_MASK) == TETROMINO_S
    }

    const func isZ(): Bool {
        (packed & TETROMINO_MASK) == TETROMINO_Z
    }

    const func isJ(): Bool {
        (packed & TETROMINO_MASK) == TETROMINO_J
    }

    const func isL(): Bool {
        (packed & TETROMINO_MASK) == TETROMINO_L
    }

    private static const ROTATION_MASK: Byte = 0b11
    private static const ROTATION_LEFT: Byte = 0b00
    private static const ROTATION_UP: Byte = 0b01
    private static const ROTATION_RIGHT: Byte = 0b10
    private static const ROTATION_DOWN: Byte = 0b11

    private static const TETROMINO_MASK: Byte = 0b111_00
    private static const TETROMINO_EMPTY: Byte = 0b000_00
    private static const TETROMINO_I: Byte = 0b001_00
    private static const TETROMINO_O: Byte = 0b010_00
    private static const TETROMINO_T: Byte = 0b011_00
    private static const TETROMINO_S: Byte = 0b100_00
    private static const TETROMINO_Z: Byte = 0b101_00
    private static const TETROMINO_J: Byte = 0b110_00
    private static const TETROMINO_L: Byte = 0b111_00
}

struct ActivePiece {
    const ActivePiece(var kind: PieceKind, var row!: Int8 = 0, var col!: Int8 = 0) {}

    const func computeMask(): UInt16 {
        match (kind.packed) {
            // I
            /**
             * ....
             * ####
             * ....
             * ....
             */
            case 0b001_00 => 0b0000_1111_0000_0000
            /**
             * ..#.
             * ..#.
             * ..#.
             * ..#.
             */
            case 0b001_01 => 0b0010_0010_0010_0010
            /**
             * ....
             * ....
             * ####
             * ....
             */
            case 0b001_10 => 0b0000_0000_1111_0000
            /**
             * .#..
             * .#..
             * .#..
             * .#..
             */
            case 0b001_11 => 0b0100_0100_0100_0100

            // O
            /**
             * ....
             * .##.
             * .##.
             * ....
             */
            case 0b010_00 | 0b010_01 | 0b010_10 | 0b010_11 => 0b0000_0110_0110_0000

            // T
            /**
             * .#..
             * ###.
             * ....
             * ....
             */
            case 0b011_00 => 0b0100_1110_0000_0000
            /**
             * .#..
             * .##.
             * .#..
             * ....
             */
            case 0b011_01 => 0b0100_0110_0100_0000
            /**
             * ....
             * ###.
             * .#..
             * ....
             */
            case 0b011_10 => 0b0000_1110_0100_0000
            /**
             * .#..
             * ##..
             * .#..
             * ....
             */
            case 0b011_11 => 0b0100_1100_0100_0000

            // S
            /**
             * .##.
             * ##..
             * ....
             * ....
             */
            case 0b100_00 => 0b0110_1100_0000_0000
            /**
             * .#..
             * .##.
             * ..#.
             * ....
             */
            case 0b100_01 => 0b0100_0110_0010_0000
            /**
             * ....
             * .##.
             * ##..
             * ....
             */
            case 0b100_10 => 0b0000_0110_1100_0000
            /**
             * #...
             * ##..
             * .#..
             * ....
             */
            case 0b100_11 => 0b1000_1100_0100_0000

            // Z
            /**
             * ##..
             * .##.
             * ....
             * ....
             */
            case 0b101_00 => 0b1100_0110_0000_0000
            /**
             * ..#.
             * .##.
             * .#..
             * ....
             */
            case 0b101_01 => 0b0010_0110_0100_0000
            /**
             * ....
             * ##..
             * .##.
             * ....
             */
            case 0b101_10 => 0b0000_1100_0110_0000
            /**
             * .#..
             * ##..
             * #...
             * ....
             */
            case 0b101_11 => 0b0100_1100_1000_0000

            // J
            /**
             * .#..
             * .#..
             * ##..
             * ....
             */
            case 0b110_00 => 0b0100_0100_1100_0000
            /**
             * #...
             * ###.
             * ....
             * ....
             */
            case 0b110_01 => 0b1000_1110_0000_0000
            /**
             * .##.
             * .#..
             * .#..
             * ....
             */
            case 0b110_10 => 0b0110_0100_0100_0000
            /**
             * ....
             * ###.
             * ..#.
             * ....
             */
            case 0b110_11 => 0b0000_1110_0010_0000

            // L
            /**
             * .#..
             * .#..
             * .##.
             * ....
             */
            case 0b111_00 => 0b0100_0100_0110_0000
            /**
             * ....
             * ###.
             * #...
             * ....
             */
            case 0b111_01 => 0b0000_1110_1000_0000
            /**
             * ##..
             * .#..
             * .#..
             * ....
             */
            case 0b111_10 => 0b1100_0100_0100_0000
            /**
             * ..#.
             * ###.
             * ....
             * ....
             */
            case 0b111_11 => 0b0010_1110_0000_0000
            case _ => 0
        }
    }
}

class Tetris {
    private static const HIDDEN_ROWS = 4
    private static const WIDTH = 10
    private static const HEIGHT = 20

    private Tetris(
        private let rows: Array<UInt16>,
        private var activePiece: ActivePiece,
        private var nextPieceKind: PieceKind,
        private let rnd: Random,
    ) {}

    init(rnd!: Random = Random()) {
        this(Array(HEIGHT + HIDDEN_ROWS, repeat: 0), ActivePiece(PieceKind.EMPTY), PieceKind.EMPTY, rnd)
    }

    func start(): Unit {
        rows.fill(0)
        activePiece = ActivePiece(getNextPieceKind(), row: Int8(HIDDEN_ROWS), col: 5)
        nextPieceKind = getNextPieceKind()
        println("Hello, Cangjie!")
    }

    func tryMoveLeft(): Bool {
        let targetCol = activePiece.col - 1
        if (!fits(activePiece.computeMask(), row: activePiece.row, col: targetCol)) {
            return false
        }

        activePiece.col = targetCol
        true
    }

    func tryMoveRight(): Bool {
        let targetCol = activePiece.col + 1
        if (!fits(activePiece.computeMask(), row: activePiece.row, col: targetCol)) {
            return false
        }

        activePiece.col = targetCol
        true
    }

    func stepDown() {}

    func hardDrop() {}

    func snapshot(into: Array<UInt16>): Unit {
        if (into.size != HEIGHT) {
            throw IllegalArgumentException("expected into.size == ${HEIGHT}, got: ${into.size}")
        }

        rows.copyTo(into, HIDDEN_ROWS, 0, HEIGHT)

        let activePieceMask = activePiece.computeMask()
        let activePieceRow = Int64(activePiece.row)
        let activePieceCol = Int64(activePiece.col)
        for (dy in 0..=3) {
            let y = activePieceRow + dy - HIDDEN_ROWS
            if (y < 0 || y >= HEIGHT) {
                continue
            }

            let bits = reverse4(activePieceMask >> (12 - 4 * dy))
            if (activePieceCol >= 0) {
                into[y] |= bits << activePieceCol
            } else {
                into[y] |= bits >> (-activePieceCol)
            }
        }
    }

    private func getNextPieceKind(): PieceKind {
        PieceKind(tetromino: (rnd.nextUInt8(7) + 1))
    }

    private func fits(mask: UInt16, row!: Int8, col!: Int8): Bool {
        if (mask == 0) {
            return false
        }

        let baseRow = Int64(row)
        let baseCol = Int64(col)

        for (dy in 0..=3) {
            for (dx in 0..=3) {
                let cell_bit = 0x8000u16 >> (dy * 4 + dx)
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
}

private func reverse4(nibble: UInt16): UInt16 {
    match (nibble & 0xF) {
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
