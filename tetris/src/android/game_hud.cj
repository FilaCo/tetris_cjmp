features {os.android}
package tetris

import tetris.binding.*
import tetris.game.PREVIEW_COUNT
import tetris.ui.*
import java.lang.*

/**
 * The board owns the drawing commands that change on every move.
 */
@Java
public class GameBoardView <: View {
    public init(context: ?Context) { super(context) }

    var painter: ?GamePainter = None
    var board: ?BoardRenderer = None

    public override func onSizeChanged(w: Int32, h: Int32, oldW: Int32, oldH: Int32): Unit {
        super.onSizeChanged(w, h, oldW, oldH)
        painter?.resizeBoard(w, h)
    }

    public override func onDraw(target: ?Canvas): Unit {
        painter?.drawBoard(target ?? return, board ?? return, getWidth(), getHeight())
    }
}

/**
 * Each preview draws its four tiles in local coordinates.
 */
@Java
public class PiecePreview <: View {
    public init(context: ?Context) { super(context) }

    var painter: ?GamePainter = None
    var preview: ?Preview = None

    public override func onDraw(target: ?Canvas): Unit {
        painter?.drawPreview(target ?? return, preview ?? return, getWidth(), getHeight())
    }
}

// Java views cannot be stored directly in a Cangjie Array.
struct PreviewSlot {
    PreviewSlot(let view: PiecePreview) {}
}

specific class HudView {
    private var boundHud: ?GameHUD
    private specific init() { boundHud = None }

    static func create(view: GameHUD): HudView {
        let adapter = HudView()
        adapter.boundHud = view
        adapter
    }

    prop hud: GameHUD { get() { boundHud.getOrThrow() } }

    specific func showScore(text: String): Unit { hud.showScore(text) }
}

specific class BoardView {
    private let view: GameBoardView
    specific init(parent: HudView) { view = parent.hud.board }
    specific func redraw(): Unit { view.invalidate() }
}

specific class PreviewView {
    private let view: PiecePreview
    specific init(parent: HudView, index: Int64) {
        view = parent.hud.pieces[index].view
    }
    specific func show(piece: Preview, label: String): Unit {
        view.preview = piece
        view.setContentDescription(caption(label))
        view.invalidate()
    }
}

class GameHUD {
    let root: FrameLayout
    let board: GameBoardView
    let pause: Button
    var layout: GameLayout
    private let rim: View
    private let scoreCaption: TextView
    private let score: TextView
    private let nextCaption: TextView
    let pieces: Array<PreviewSlot>

    GameHUD(painter: GamePainter, state: ViewState, pauseButton: Button, private let ui: AndroidControls) {
        layout = GameLayout(0.0, 0.0)
        root = FrameLayout(ui.context)
        rim = View(ui.context)
        rim.setBackground(ui.rounded(color(PANEL), Int32(RIM_RADIUS)))
        board = GameBoardView(ui.context)
        board.painter = painter
        board.board = state.board
        board.setBackground(ui.rounded(color(FIELD), Int32(FIELD_RADIUS)))
        scoreCaption = hudText(ui, SCORE_LABEL, 14.0, LILAC)
        score = hudText(ui, state.scoreText, 26.0, CREAM)
        nextCaption = hudText(ui, NEXT_LABEL, 14.0, LILAC)
        pieces = Array(PREVIEW_COUNT) { _ =>
            let piece = PiecePreview(ui.context)
            piece.painter = painter
            piece.setBackground(ui.rounded(color(PANEL), Int32(PREVIEW_RADIUS)))
            PreviewSlot(piece)
        }
        pause = pauseButton
        root.addView(rim)
        root.addView(board)
        root.addView(scoreCaption)
        root.addView(score)
        root.addView(nextCaption)
        for (piece in pieces) { root.addView(piece.view) }
        root.addView(pause)
    }

    func showScore(text: String): Unit { score.setText(caption(text)) }

    func resize(w: Int32, h: Int32) {
        let scale = Float64(ui.density)
        layout = GameLayout(Float64(w) / scale, Float64(h) / scale)
        place(rim, layout.rim)
        place(board, layout.board)
        place(scoreCaption, layout.scoreCaption)
        place(score, layout.score)
        place(nextCaption, layout.nextCaption)
        for (i in 0..PREVIEW_COUNT) { place(pieces[i].view, layout.preview(i)) }
        place(pause, layout.pause)
    }

    private func place(child: View, area: BoardRect) {
        let scale = Float64(ui.density)
        let params = FrameLayout_LayoutParams(max(0i32, Int32(area.width * scale + 0.5)),
            max(0i32, Int32(area.height * scale + 0.5)), Gravity.LEFT | Gravity.TOP)
        params.leftMargin = Int32(area.x * scale + 0.5)
        params.topMargin = Int32(area.y * scale + 0.5)
        child.setLayoutParams(params)
    }
}

private func hudText(ui: AndroidControls, value: String, size: Float32, rgb: Int64) {
    let label = TextView(ui.context)
    label.setTypeface(ui.font)
    label.setTextSize(0, size * ui.density)
    label.setTextColor(color(rgb))
    label.setIncludeFontPadding(false)
    label.setGravity(Gravity.CENTER)
    label.setText(caption(value))
    label
}
