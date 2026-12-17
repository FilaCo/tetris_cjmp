features {os.ios}
package tetris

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
        super(frame)
        backgroundColor = Theme.field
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
        paintBoard(boardLayout(bounds), rect, renderer)
    }

    let renderer = BoardRenderer()

    func refreshBoard() {
        let layout = boardLayout(bounds)
        renderer.changes { col, row, width =>
            setNeedsDisplayInRect(cgRect(layout.rect(col: col, row: row, width: width, height: 1)))
        }
    }

    private var lastWidth = 0.0
    private var lastHeight = 0.0
}
