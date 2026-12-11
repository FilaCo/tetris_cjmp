package tetris

import std.random.Random

private const SPAWN_COL = WIDTH / 2

interface PieceSource {
    func next(): PieceKind
}

class RandomPieceSource <: PieceSource {
    RandomPieceSource(private let rnd!: Random = Random()) {}

    public func next(): PieceKind {
        PieceKind(tetromino: (rnd.nextUInt8(Byte(TETROMINO_COUNT)) + 1))
    }
}

class Tetris<T> where T <: PieceSource {
    private Tetris(
        private let source: T,
        private let board: Board,
        private var activePiece: ActivePiece,
        private var nextPieceKind: PieceKind,
    ) {}

    init(source: T) {
        this(source, Board(), ActivePiece(PieceKind.EMPTY), PieceKind.EMPTY)
    }

    func start() {
        board.clear()
        activePiece = ActivePiece(source.next(), row: Int8(HIDDEN_ROWS), col: Int8(SPAWN_COL))
        nextPieceKind = source.next()
    }

    func tryMoveLeft() {
        let targetCol = activePiece.col - 1
        if (!board.fits(activePiece.boardMask(), row: activePiece.row, col: targetCol)) {
            return false
        }

        activePiece.col = targetCol
        true
    }

    func tryMoveRight() {
        let targetCol = activePiece.col + 1
        if (!board.fits(activePiece.boardMask(), row: activePiece.row, col: targetCol)) {
            return false
        }

        activePiece.col = targetCol
        true
    }

    func snapshot(into: Array<UInt16>) {
        board.snapshot(into, active: activePiece)
    }
}
