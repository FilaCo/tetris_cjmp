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

    let board = GameBoardView()
    let pause = GameButton("", Theme.peach)

    func previewAt(index: Int64) { pieces[index] }

    func showScore(text: String) { score.text = NSString(text) }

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
    static func create(view: GameHUD) {
        let adapter = HudView()
        adapter.boundHud = view
        adapter
    }

    prop hud: GameHUD { get() { boundHud.getOrThrow() } }

    specific func showScore(text: String): Unit { hud.showScore(text) }

    private var boundHud: ?GameHUD

    private specific init() { boundHud = None }
}

specific class BoardView {
    specific init(parent: HudView) { view = parent.hud.board }

    specific func redraw(): Unit { view.refreshBoard() }

    private let view: GameBoardView
}

specific class PreviewView {
    specific init(parent: HudView, index: Int64) { view = parent.hud.previewAt(index) }

    specific func show(piece: Preview, label: String): Unit { view.update(piece, label) }

    private let view: PiecePreview
}
