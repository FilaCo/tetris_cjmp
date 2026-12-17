features {user.tetris.apple, os.ios}
package tetris

import tetris.game.*
import tetris.ui.*
import objc.lang.*
import tetris.foundation.*

/**
 * Score and upcoming pieces above the interactive playfield.
 */
@ObjC
class GameHUD <: UIView {
    let board = GameBoardView()
    let pause = GameButton("", Theme.peach)

    public init() {
        super(CGRect())
        addSubview(caption)
        addSubview(score)
        addSubview(next)
        addSubview(pause)
        pause.accessibilityLabel = NSString("Pause")
        pause.tintColor = Theme.field
        pause.setImageForState(UIImage.systemImageNamed(NSString("pause.fill")), UIControlStateNormal)
        style(rim, Theme.panel, 16.0)
        addSubview(rim)
        board.layer.cornerRadius = 11.0
        board.clipsToBounds = true
        addSubview(board)
        for (piece in pieces) {
            addSubview(piece)
        }
    }

    func update(game: GameSession) {
        if (game.score != points) {
            points = game.score
            score.text = NSString(points.toString())
        }
        for (index in 0..PREVIEW_COUNT) {
            let (kind, mask) = game.preview(index)
            pieces[index].update(kind, mask)
        }
    }

    public override func layoutSubviews(): Unit {
        super.layoutSubviews()
        let w = bounds.size.width
        let h = bounds.size.height
        let header = 88.0
        let aspect = Float64(HEIGHT) / Float64(WIDTH)
        let width = max(0.0, min(w - 26.0, (h - header - 28.0) / aspect))
        let fieldHeight = width * aspect
        let x = (w - width) / 2.0
        let y = (h - fieldHeight + header) / 2.0
        let strip = BoardLayout.skylineHeight(width)
        let boardHeight = fieldHeight + strip

        rim.layer.frame = box(x: x - 5.0, y: y - strip - 5.0, width: width + 10.0, height: boardHeight + 10.0)
        board.layer.frame = box(x: x, y: y - strip, width: width, height: boardHeight)

        // On short screens the header can extend beyond the board's edges.
        let row = max(width, min(320.0, w - 32.0))
        layoutHeader(x: (w - row) / 2.0, y: y - header, width: row)
    }

    private let caption = label("SCORE", 14.0, color: Theme.lilac)
    private let score = label("0", 28.0)
    private let next = label("NEXT", 14.0, color: Theme.lilac)
    private let rim = UIView()
    private let pieces = Array(PREVIEW_COUNT, { index => PiecePreview(index) })
    private var points = 0

    private func layoutHeader(x!: Float64, y!: Float64, width!: Float64) {
        let gap = 8.0
        let side = min(48.0, max(0.0, width / 7.0))
        let count = Float64(PREVIEW_COUNT)
        let strip = count * side + (count - 1.0) * gap
        // Allow more room for score digits than for the fixed-size pause button.
        let start = x + (width - strip) / 2.0 + 16.0
        let scoreWidth = max(0.0, start - x - gap)
        caption.layer.frame = box(x: x, y: y, width: scoreWidth, height: 18.0)
        next.layer.frame = box(x: start, y: y, width: strip, height: 18.0)
        score.layer.frame = box(x: x, y: y + 20.0, width: scoreWidth, height: side)
        for (i in 0..PREVIEW_COUNT) {
            pieces[i].layer.frame = box(x: start + Float64(i) * (side + gap), y: y + 20.0, width: side, height: side)
        }
        pause.layer.frame = box(
            x: x + width - 48.0, y: y + 20.0 + (side - 48.0) / 2.0,
            width: 48.0, height: 48.0
        )
    }
}

/**
 * The preview uses the same tile artwork and orientation as the board.
 */
@ObjC
private class PiecePreview <: UIView {
    init(index: Int64) {
        super(CGRect())
        position = index + 1
        isAccessibilityElement = true
        style(this, Theme.panel, 12.0)
        for (tile in tiles) {
            tile.hidden = true
            addSubview(tile)
        }
    }

    func update(kind: CellKind, shape: UInt16) {
        // Each spawn mask identifies a distinct piece.
        if (shape == mask) { return }
        mask = shape
        unpackTiles(mask, into: offsets)
        shapeCenter = previewCenter(offsets)
        let name = match (kind) {
            case I => "I"
            case O => "O"
            case T => "T"
            case S => "S"
            case Z => "Z"
            case J => "J"
            case L => "L"
            case Empty => ""
        }
        accessibilityLabel = NSString("Piece ${position}, ${name}")
        let image = tileFor(kind)
        for (tile in tiles) {
            tile.image = image
            tile.hidden = false
        }
        setNeedsLayout()
    }

    public override func layoutSubviews(): Unit {
        super.layoutSubviews()
        if (mask == 0) { return }
        let side = bounds.size.width
        let cell = side / 5.0
        let (cx, cy) = shapeCenter
        for (index in 0..tiles.size) {
            let i = offsets[index]
            tiles[index].layer.frame = box(
                x: side / 2.0 + (Float64(i % 4) - cx) * cell, y: side / 2.0 + (Float64(i / 4) - cy) * cell,
                width: cell, height: cell
            )
        }
    }

    private let position: Int64
    private let tiles = Array(TILES_PER_PIECE, { _ => UIImageView(tileFor(CellKind.O)) })
    private let offsets = Array(TILES_PER_PIECE, repeat: 0)
    private var shapeCenter = (0.0, 0.0)
    private var mask = 0u16
}
