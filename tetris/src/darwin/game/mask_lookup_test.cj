features {user.tetris.apple, os.darwin}
package tetris.game

import std.random.Random
import std.unittest.*
import std.unittest.testmacro.*

/**
 * Eight piece kinds (including empty), each with four rotations.
 */
type FixedMaskTable = VArray<UInt16, $32>

/**
 * Keep the reference masks in diagram order (top-left cell first, in the high bit)
 * so the tests can check the board layout independently.
 */
const func matchedMask(key: Byte): UInt16 {
    match (key) {
        // I
        case 0b001_00 => 0b0000_1111_0000_0000
        case 0b001_01 => 0b0010_0010_0010_0010
        case 0b001_10 => 0b0000_0000_1111_0000
        case 0b001_11 => 0b0100_0100_0100_0100

        // O
        case 0b010_00 | 0b010_01 | 0b010_10 | 0b010_11 => 0b0000_0110_0110_0000

        // T
        case 0b011_00 => 0b0100_1110_0000_0000
        case 0b011_01 => 0b0100_0110_0100_0000
        case 0b011_10 => 0b0000_1110_0100_0000
        case 0b011_11 => 0b0100_1100_0100_0000

        // S
        case 0b100_00 => 0b0110_1100_0000_0000
        case 0b100_01 => 0b0100_0110_0010_0000
        case 0b100_10 => 0b0000_0110_1100_0000
        case 0b100_11 => 0b1000_1100_0100_0000

        // Z
        case 0b101_00 => 0b1100_0110_0000_0000
        case 0b101_01 => 0b0010_0110_0100_0000
        case 0b101_10 => 0b0000_1100_0110_0000
        case 0b101_11 => 0b0100_1100_1000_0000

        // J
        case 0b110_00 => 0b1000_1110_0000_0000
        case 0b110_01 => 0b0110_0100_0100_0000
        case 0b110_10 => 0b0000_1110_0010_0000
        case 0b110_11 => 0b0100_0100_1100_0000

        // L
        case 0b111_00 => 0b0010_1110_0000_0000
        case 0b111_01 => 0b0100_0100_0110_0000
        case 0b111_10 => 0b0000_1110_1000_0000
        case 0b111_11 => 0b1100_0100_0100_0000
        case _ => 0
    }
}

private let fixedMasks = FixedMaskTable({ key => matchedMask(Byte(key)) })

@Test
private class MaskLookupBench {
    init() { this(0) }

    private static let rng = Random(BENCH_SEED)
    private static let keys = Array<Byte>(BENCH_SAMPLE_COUNT, { _ => rng.nextUInt8(Byte(PLAYABLE_KEY_COUNT)) + FIRST_PIECE_KEY })

    private MaskLookupBench(private var checksum: Int64) {}

    @TestCase[index in 0..=Int64(Byte.Max)]
    private func allKeysAgree(index: Int64) {
        // arrange
        let key = Byte(index)
        let expected = matchedMask(key)

        // act
        let core = ActivePiece(PieceKind(key)).boardMask()
        let fixed = fixedMask(key)

        // assert
        for (bit in 0..(MASK_SIDE * MASK_SIDE)) {
            let referenceBit = MASK_SIDE * MASK_SIDE - 1 - bit
            @Expect((expected >> referenceBit) & 1u16, (core >> bit) & 1u16)
        }
        @Expect(expected, fixed)
    }

    @Bench
    private func lookupMatch() {
        var sum = 0
        for (key in keys) {
            sum += Int64(matchedMask(key))
        }
        checksum = sum
    }

    @Bench
    private func lookupArray() {
        var sum = 0
        for (key in keys) {
            sum += Int64(ActivePiece(PieceKind(key)).boardMask())
        }
        checksum = sum
    }

    @Bench
    private func lookupVArray() {
        var sum = 0
        for (key in keys) {
            sum += Int64(fixedMask(key))
        }
        checksum = sum
    }
}

private func fixedMask(key: Byte) {
    if (Int64(key) < fixedMasks.size) { fixedMasks[Int64(key)] } else { 0u16 }
}
