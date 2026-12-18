features {os.ios}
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
    /**
     * Creates the score, previews, pause control and board.
     */
    public init() {
        super(CGRect())
        hudView = HudView(board, score, pieces)
        addSubview(caption)
        addSubview(score)
        addSubview(next)
        addSubview(pause)
        pause.accessibilityLabel = NSString(PAUSE_LABEL)
        pause.tintColor = Theme.field
        pause.setImageForState(UIImage.systemImageNamed(NSString("pause.fill")), UIControlStateNormal)
        style(rim, Theme.panel, RIM_RADIUS)
        addSubview(rim)
        board.layer.cornerRadius = FIELD_RADIUS
        board.clipsToBounds = true
        addSubview(board)
        for (piece in pieces) {
            addSubview(piece)
        }
    }

    /**
     * Fits the game controls and board to the available bounds.
     */
    public override func layoutSubviews(): Unit {
        super.layoutSubviews()
        let layout = GameLayout(bounds.size.width, bounds.size.height)
        rim.layer.frame = cgRect(layout.rim)
        board.layer.frame = cgRect(layout.board)
        caption.layer.frame = cgRect(layout.scoreCaption)
        next.layer.frame = cgRect(layout.nextCaption)
        score.layer.frame = cgRect(layout.score)
        pause.layer.frame = cgRect(layout.pause)
        for (i in 0..PREVIEW_COUNT) {
            pieces[i].layer.frame = cgRect(layout.preview(i))
        }
    }

    let hudView: HudView
    let board = GameBoardView()
    let pause = GameButton("", Theme.peach)

    private let caption = label(SCORE_LABEL, 14.0, color: Theme.lilac)
    private let score = label("0", 28.0)
    private let next = label(NEXT_LABEL, 14.0, color: Theme.lilac)
    private let rim = UIView()
    private let pieces = Array(PREVIEW_COUNT, { _ => PiecePreview() })
}

/**
 * The preview uses the same tile artwork and orientation as the board.
 */
@ObjC
class PiecePreview <: UIView {
    /**
     * Creates the tiles for one upcoming piece.
     */
    public init() {
        super(CGRect())
        isAccessibilityElement = true
        style(this, Theme.panel, PREVIEW_RADIUS)
        for (tile in tiles) {
            tile.hidden = true
            addSubview(tile)
        }
    }

    /**
     * Centers the current piece in its preview.
     */
    public override func layoutSubviews(): Unit {
        super.layoutSubviews()
        let area = BoardRect(0.0, 0.0, bounds.size.width, bounds.size.height)
        preview?.draw(area) { index, frame =>
            tiles[index].layer.frame = cgRect(frame)
        }
    }

    func update(piece: Preview, label: String) {
        preview = piece
        accessibilityLabel = NSString(label)
        let image = tileFor(piece.kind)
        for (tile in tiles) {
            tile.image = image
            tile.hidden = false
        }
        setNeedsLayout()
    }

    private let tiles = Array(TILES_PER_PIECE, { _ => UIImageView(tileFor(CellKind.O)) })
    private var preview: ?Preview = None
}

specific class HudView {
    HudView(
        let board: GameBoardView,
        private let score: UILabel,
        private let pieces: Array<PiecePreview>
    ) {}

    func previewAt(index: Int64) { pieces[index] }

    specific func showScore(text: String): Unit { score.text = NSString(text) }

    private specific init(source: HudView) {
        this(source.board, source.score, source.pieces)
    }
}

specific class BoardView {
    specific init(parent: HudView) { this(parent.board) }

    specific func redraw(): Unit { view.refreshBoard() }

    private BoardView(private let view: GameBoardView) {}
}

specific class PreviewView {
    specific init(parent: HudView, index: Int64) { this(parent.previewAt(index)) }

    specific func show(piece: Preview, label: String): Unit { view.update(piece, label) }

    private PreviewView(private let view: PiecePreview) {}
}
