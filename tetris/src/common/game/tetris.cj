@NonProduct
features {}
package tetris.game

import std.random.Random

/**
 * Number of permutations of the seven tetrominoes (7!).
 */
private const BAG_PERMUTATIONS = 5040u16

interface PieceSource {
    func reset(): Unit
    func next(): PieceKind
}

class BagPieceSource <: PieceSource {
    /**
     * Starts a fresh shuffle of all seven pieces.
     */
    public func reset(): Unit {
        remaining = bag.size
        rank = Int64(rnd.nextUInt16(BAG_PERMUTATIONS))
    }

    /**
     * Draws one piece without replacement, refilling an empty bag.
     */
    public func next(): PieceKind {
        if (remaining == 0) { reset() }

        // Decode one Fisher-Yates choice at a time in bases 7, 6, ..., 1.
        let index = rank % remaining
        rank = rank / remaining
        remaining--
        let code = bag[index]
        bag[index] = bag[remaining]
        bag[remaining] = code
        PieceKind(tetromino: code)
    }

    init(rnd!: Random = Random()) {
        this(rnd, Array<Byte>(TETROMINO_COUNT, { i => Byte(i + 1) }))
    }

    private BagPieceSource(
        private let rnd: Random,
        private let bag: Array<Byte>,
        private var remaining!: Int64 = 0,
        private var rank!: Int64 = 0,
    ) {}
}

private const SPAWN_COL = (WIDTH - MASK_SIDE) / 2
private const SPAWN_ROW = SKYLINE_ROW - 1
private const TURN_DIRECTIONS = 2

class Tetris {
    init(source: PieceSource) {
        this(source, Board(), ActivePiece(PieceKind.EMPTY), Array(PREVIEW_COUNT, repeat: PieceKind.EMPTY))
    }

    prop skyline: UInt32 { get() { board.skyline(activePiece) } }
    prop hasFullRows: Bool { get() { full != 0 } }
    prop clearingRows: UInt32 { get() { UInt32(full >> HIDDEN_ROWS) } }

    func start() {
        source.reset()
        board.clear()
        full = 0

        for (index in 0..PREVIEW_COUNT) {
            queue[index] = source.next()
        }
        spawnNext()
    }

    func spawnNext() {
        // Align the bottom occupied row with the last hidden row.
        let kind = queue[0]
        let row = if (kind.cellCode == O_CODE) { SPAWN_ROW - 1 } else { SPAWN_ROW }
        let candidate = ActivePiece(kind, row: Int8(row), col: Int8(SPAWN_COL))

        for (index in 1..PREVIEW_COUNT) {
            queue[index - 1] = queue[index]
        }
        queue[PREVIEW_COUNT - 1] = source.next()

        if (!place(candidate)) { return false }

        // A blocked entry step leaves the piece in the hidden rows.
        tryMoveDown()
        true
    }

    func preview(index: Int64) {
        let kind = queue[index]
        (decodeCell(kind.cellCode), ActivePiece(kind).boardMask())
    }

    func tryMoveLeft() { move(dx: -1, dy: 0) }
    func tryMoveRight() { move(dx: 1, dy: 0) }
    func tryMoveDown() { move(dx: 0, dy: 1) }

    func drop() {
        while (tryMoveDown()) {}
    }

    /**
     * A lock is legal if at least one occupied cell reaches the visible board.
     */
    func lock() {
        let visible = activePiece.reachesRow(HIDDEN_ROWS)
        full = board.lock(activePiece)
        activePiece = ActivePiece(PieceKind.EMPTY)

        if (!visible) { full = 0 }
        visible
    }

    func compact() {
        let cleared = board.compact(full)
        full = 0
        cleared
    }

    func rotate(clockwise!: Bool) {
        let key = activePiece.kind.packed
        let kind = activePiece.kind.cellCode
        if (kind == O_CODE) { return }

        let rotation = key & ROTATION_MASK
        let step = if (clockwise) { 1u8 } else { ROTATION_MASK }
        let target = (rotation + step) & ROTATION_MASK
        let next = PieceKind(tetromino: kind, rotation: target)

        let table = if (kind == I_CODE) { I_KICKS } else { COMMON_KICKS }
        let index = TURN_DIRECTIONS * Int64(rotation) + (if (clockwise) { 0 } else { 1 })

        for ((dx, dy) in table[index]) {
            if (place(ActivePiece(next, row: activePiece.row - dy, col: activePiece.col + dx))) {
                return
            }
        }
    }

    func snapshot(into: Array<UInt32>) { board.snapshot(into, active: activePiece) }

    private Tetris(
        private let source: PieceSource,
        private let board: Board,
        private var activePiece: ActivePiece,
        private let queue: Array<PieceKind>,
        private var full!: UInt64 = 0,
    ) {}

    private func place(candidate: ActivePiece) {
        if (!board.fits(candidate.boardMask(), row: candidate.row, col: candidate.col)) {
            return false
        }
        activePiece = candidate
        true
    }

    private func move(dx!: Int8, dy!: Int8) {
        place(ActivePiece(activePiece.kind, row: activePiece.row + dy, col: activePiece.col + dx))
    }
}
