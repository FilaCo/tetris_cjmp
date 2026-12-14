package tetris_ios

import objc.lang.*
import tetris.{GameSession, GameAction, WIDTH, HEIGHT}
import tetris_ios.foundation.{UIView, CGRect, CGPoint, NSSet, UIEvent, UITouch}

/**
 * Displays a game session and handles horizontal drag input.
 */
@ObjC
public class TetrisUIView <: UIView {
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
            GameSession(),
            boardBuf: Array(HEIGHT, repeat: 0),
            nextBuf: Array(HEIGHT, repeat: 0),
            highlighted: 0,
            touchStart: None,
            dragAxis: DragAxis.Undecided,
            previousOffsetX: 0.0,
            remainder: 0.0,
            lastWidth: 0.0,
            lastHeight: 0.0
        )
    }

    /**
     * Records the starting position for a new drag.
     */
    public override func touchesBeganWithEvent(touches: NSSet, event: ?UIEvent): Unit {
        resetDrag()
        touchStart = touchLocation(touches)
    }

    /**
     * Moves the active piece as the drag crosses columns.
     */
    public override func touchesMovedWithEvent(touches: NSSet, event: ?UIEvent): Unit {
        updateDrag(touches)
    }

    /**
     * Applies the final drag offset and clears gesture state.
     */
    public override func touchesEndedWithEvent(touches: NSSet, event: ?UIEvent): Unit {
        updateDrag(touches)
        resetDrag()
    }

    /**
     * Discards the cancelled drag.
     */
    public override func touchesCancelledWithEvent(touches: NSSet, event: ?UIEvent): Unit {
        resetDrag()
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
        drawBoard(BoardLayout.fitting(bounds), rect, boardBuf, highlighted)
    }

    private TetrisUIView(
        frame: CGRect,
        private let session: GameSession,
        private let boardBuf!: Array<UInt32>,
        private let nextBuf!: Array<UInt32>,
        private var highlighted!: UInt32,

        private var touchStart!: ?CGPoint,
        private var dragAxis!: DragAxis,
        private var previousOffsetX!: Float64,
        private var remainder!: Float64,

        private var lastWidth!: Float64,
        private var lastHeight!: Float64
    ) {
        super(frame)

        session.newGame()
        session.snapshot(boardBuf)
    }

    private func touchLocation(touches: NSSet) {
        touches.anyObject()
            .flatMap { obj => obj as UITouch }
            .map { touch => touch.locationInView(this) }
    }

    private func resetDrag() {
        touchStart = None
        dragAxis = DragAxis.Undecided
        previousOffsetX = 0.0
        remainder = 0.0
    }

    private func updateDrag(touches: NSSet) {
        let start = touchStart ?? return
        let point = touchLocation(touches) ?? return
        let offsetX = point.x - start.x
        let layout = BoardLayout.fitting(bounds)
        let size = layout.cellSize
        if (size <= 0.0) {
            return
        }

        if (let DragAxis.Vertical <- dragAxis) {
            return
        }
        if (let DragAxis.Undecided <- dragAxis) {
            let offsetY = point.y - start.y
            let dx = max(offsetX, -offsetX)
            let dy = max(offsetY, -offsetY)
            if (max(dx, dy) < size) {
                return
            }
            if (dy >= dx) {
                dragAxis = DragAxis.Vertical
                return
            }
            dragAxis = DragAxis.Horizontal
        }

        let delta = offsetX - previousOffsetX
        previousOffsetX = offsetX
        if (delta * remainder < 0.0) {
            remainder = 0.0
        }
        remainder += delta

        let steps = Int64(remainder / size)
        if (steps == 0) {
            return
        }
        remainder -= Float64(steps) * size

        let action = if (steps > 0) { GameAction.MoveRight } else { GameAction.MoveLeft }
        for (_ in 0..min(max(steps, -steps), WIDTH)) {
            session.apply(action)
        }
        refreshBoard(layout)
    }

    private func refreshBoard(layout: BoardLayout) {
        session.snapshot(nextBuf)
        let nextHighlight = session.clearingRows

        invalidateChanges(boardBuf, nextBuf, highlighted, nextHighlight) { col, row, width =>
            setNeedsDisplayInRect(layout.rect(col, row, width, 1))
        }

        nextBuf.copyTo(boardBuf, 0, 0, HEIGHT)
        highlighted = nextHighlight
    }
}

private enum DragAxis {
    | Undecided
    | Horizontal
    | Vertical
}
