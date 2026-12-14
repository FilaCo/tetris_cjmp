package tetris_ios

import objc.lang.*
import tetris.{GameSession, GameAction, CellKind, cellAt, WIDTH, HEIGHT}
import tetris_ios.foundation.{UIView, CGRect, CGPoint, UIColor, UIRectFill, NSSet, UIEvent, UITouch}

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
        this(frame, GameSession(), Array(HEIGHT, repeat: 0))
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
        let layout = BoardLayout(bounds)
        UIColor.blackColor.setFill()
        UIRectFill(rect)

        for (row in 0..HEIGHT) {
            let rowBits = boardBuf[row]
            if (rowBits == 0) {
                continue
            }
            for (col in 0..WIDTH) {
                let kind = cellAt(rowBits, col)
                if (let CellKind.Empty <- kind) { continue }
                let cell = layout.rect(col, row, 1, 1)
                if (intersects(cell, rect)) {
                    let color = if ((highlighted & (1u32 << row)) != 0) {
                        UIColor.whiteColor
                    } else {
                        kind.fillColor ?? continue
                    }
                    color.setFill()
                    UIRectFill(cell)
                }
            }
        }
    }

    private let nextBuf = Array<UInt32>(HEIGHT, repeat: 0)
    private var highlighted = 0u32

    private var touchStart: ?CGPoint = None
    private var dragAxis = DragAxis.Undecided
    private var previousOffsetX = 0.0
    private var remainder = 0.0

    private var lastWidth = 0.0
    private var lastHeight = 0.0

    private TetrisUIView(
        frame: CGRect,
        private let session: GameSession,
        private let boardBuf: Array<UInt32>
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
        let layout = BoardLayout(bounds)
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

private struct BoardLayout {
    let cellSize: Float64

    init(area: CGRect) {
        cellSize = min(area.size.width / Float64(WIDTH), area.size.height / Float64(HEIGHT))
        x = area.origin.x + (area.size.width - Float64(WIDTH) * cellSize) / 2.0
        y = area.origin.y + (area.size.height - Float64(HEIGHT) * cellSize) / 2.0
    }

    func rect(col: Int64, row: Int64, width: Int64, height: Int64) {
        var result = CGRect()
        result.origin.x = x + Float64(col) * cellSize
        result.origin.y = y + Float64(row) * cellSize
        result.size.width = Float64(width) * cellSize
        result.size.height = Float64(height) * cellSize
        result
    }

    private let x: Float64
    private let y: Float64
}

private func intersects(a: CGRect, b: CGRect) {
    a.origin.x < b.origin.x + b.size.width &&
        a.origin.x + a.size.width > b.origin.x &&
        a.origin.y < b.origin.y + b.size.height &&
        a.origin.y + a.size.height > b.origin.y
}

extend CellKind {
    prop fillColor: ?UIColor {
        get() {
            match (this) {
                case Empty => None
                case I => UIColor.cyanColor
                case O => UIColor.yellowColor
                case T => UIColor.purpleColor
                case S => UIColor.greenColor
                case Z => UIColor.redColor
                case J => UIColor.blueColor
                case L => UIColor.orangeColor
            }
        }
    }
}
