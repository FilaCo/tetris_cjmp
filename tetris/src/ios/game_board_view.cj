features {user.tetris.apple, os.ios}
package tetris

import tetris.game.*
import tetris.ui.*
import objc.lang.*
import tetris.foundation.{UIView, CGRect}

/**
 * Draws the latest snapshot and invalidates only changed regions.
 */
@ObjC
class GameBoardView <: UIView {
    /**
     * Creates a game view with a zero frame.
     */
    public init() {
        this(CGRect())
    }

    /**
     * Creates a game view in the supplied frame.
     */
    @ForeignName["initWithFrame:"]
    public init(frame: CGRect) {
        this(
            frame,
            boardBuf: Array(HEIGHT, repeat: 0),
            nextBuf: Array(HEIGHT, repeat: 0),
            highlighted: 0,
            skyline: 0,
            lastWidth: 0.0,
            lastHeight: 0.0
        )
    }

    /**
     * Requests a redraw when the board changes size.
     */
    public override func layoutSubviews(): Unit {
        super.layoutSubviews()
        let area = bounds
        if (area.size.width != lastWidth || area.size.height != lastHeight) {
            lastWidth = area.size.width
            lastHeight = area.size.height
            setNeedsDisplay()
        }
    }

    /**
     * Draws the board cells intersecting the invalidated rectangle.
     */
    public override func drawRect(rect: CGRect): Unit {
        paintBoard(boardLayout(bounds), rect, boardBuf, highlighted, skyline)
    }

    private GameBoardView(
        frame: CGRect,
        private var boardBuf!: Array<UInt32>,
        private var nextBuf!: Array<UInt32>,
        private var highlighted!: UInt32,
        private var skyline!: UInt32,

        private var lastWidth!: Float64,
        private var lastHeight!: Float64
    ) {
        super(frame)

        backgroundColor = Theme.field
    }

    func refreshBoard(session: GameSession) {
        let layout = boardLayout(bounds)
        session.snapshot(nextBuf)
        let nextHighlight = session.clearingRows

        let nextSkyline = session.skyline
        if (skyline != nextSkyline) {
            skyline = nextSkyline
            setNeedsDisplayInRect(cgRect(layout.rect(col: 0, row: SKYLINE_OFFSET, width: WIDTH, height: 1)))
        }

        invalidateChanges(before: boardBuf, after: nextBuf,
            previousHighlight: highlighted, nextHighlight: nextHighlight) { col, row, width =>
            setNeedsDisplayInRect(cgRect(layout.rect(col: col, row: row, width: width, height: 1)))
        }

        let previous = boardBuf
        boardBuf = nextBuf
        nextBuf = previous
        highlighted = nextHighlight
    }
}
