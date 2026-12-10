package tetris_ios

import objc.lang.*
import tetris.{GameSession, GameAction}
import tetris_ios.foundation.{UIView, CGRect, CGPoint, UIColor, UIRectFill, NSSet, UIEvent, UITouch}

private const COLS: Int64 = 10
private const ROWS: Int64 = 20

private enum DragAxis {
    | Undecided
    | Horizontal
    | Vertical
}

private func intersects(a: CGRect, b: CGRect): Bool {
    a.origin.x < b.origin.x + b.size.width &&
        a.origin.x + a.size.width > b.origin.x &&
        a.origin.y < b.origin.y + b.size.height &&
        a.origin.y + a.size.height > b.origin.y
}

private struct BoardLayout {
    let cellSize: Float64
    let x: Float64
    let y: Float64

    init(area: CGRect) {
        cellSize = min(area.size.width / Float64(COLS), area.size.height / Float64(ROWS))
        x = area.origin.x + (area.size.width - Float64(COLS) * cellSize) / 2.0
        y = area.origin.y + (area.size.height - Float64(ROWS) * cellSize) / 2.0
    }

    func rect(col: Int64, row: Int64, width: Int64, height: Int64): CGRect {
        var result = CGRect()
        result.origin.x = x + Float64(col) * cellSize
        result.origin.y = y + Float64(row) * cellSize
        result.size.width = Float64(width) * cellSize
        result.size.height = Float64(height) * cellSize
        result
    }
}

@ObjC
public class TetrisUIView <: UIView {
    private let nextBuf = Array<UInt16>(ROWS, repeat: 0)
    private var touchStart: ?CGPoint = None
    private var dragAxis = DragAxis.Undecided
    private var previousOffsetX = 0.0
    private var remainder = 0.0
    private var lastWidth = 0.0
    private var lastHeight = 0.0

    public init() {
        this(CGRect())
    }

    @ForeignName["initWithFrame:"]
    public init(frame: CGRect) {
        this(frame, GameSession(), Array(ROWS, repeat: 0))
    }

    private TetrisUIView(
        frame: CGRect,
        private let session: GameSession,
        private let boardBuf: Array<UInt16>
    ) {
        super(frame)

        session.newGame()
        session.snapshot(boardBuf)
    }

    public override func touchesBeganWithEvent(touches: NSSet, event: ?UIEvent): Unit {
        resetDrag()
        touchStart = touchLocation(touches)
    }

    public override func touchesMovedWithEvent(touches: NSSet, event: ?UIEvent): Unit {
        updateDrag(touches)
    }

    public override func touchesEndedWithEvent(touches: NSSet, event: ?UIEvent): Unit {
        updateDrag(touches)
        resetDrag()
    }

    public override func touchesCancelledWithEvent(touches: NSSet, event: ?UIEvent): Unit {
        resetDrag()
    }

    private func touchLocation(touches: NSSet): ?CGPoint {
        touches.anyObject()
            .flatMap { obj => obj as UITouch }
            .map { touch => touch.locationInView(this) }
    }

    private func resetDrag(): Unit {
        touchStart = None
        dragAxis = DragAxis.Undecided
        previousOffsetX = 0.0
        remainder = 0.0
    }

    private func updateDrag(touches: NSSet): Unit {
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
        for (_ in 0..min(max(steps, -steps), COLS)) {
            session.apply(action)
        }
        refreshBoard(layout)
    }

    private func refreshBoard(layout: BoardLayout): Unit {
        session.snapshot(nextBuf)
        var changedCols: UInt16 = 0
        var firstRow = ROWS
        var lastRow: Int64 = 0
        for (row in 0..ROWS) {
            let changed = boardBuf[row] ^ nextBuf[row]
            if (changed != 0) {
                boardBuf[row] = nextBuf[row]
                changedCols |= changed
                firstRow = min(firstRow, row)
                lastRow = row
            }
        }
        if (changedCols == 0) {
            return
        }
        var firstCol: Int64 = 0
        var lastCol = COLS - 1
        while ((changedCols & (1u16 << firstCol)) == 0) {
            firstCol++
        }
        while ((changedCols & (1u16 << lastCol)) == 0) {
            lastCol--
        }
        setNeedsDisplayInRect(layout.rect(firstCol, firstRow, lastCol - firstCol + 1, lastRow - firstRow + 1))
    }

    public override func layoutSubviews(): Unit {
        super.layoutSubviews()
        let area = bounds
        if (area.size.width != lastWidth || area.size.height != lastHeight) {
            lastWidth = area.size.width
            lastHeight = area.size.height
            setNeedsDisplay()
        }
    }

    public override func drawRect(rect: CGRect): Unit {
        let layout = BoardLayout(bounds)
        UIColor.blackColor.setFill()
        UIRectFill(rect)
        UIColor.whiteColor.setFill()
        for (row in 0..ROWS) {
            let rowBits = boardBuf[row]
            if (rowBits == 0) {
                continue
            }
            for (col in 0..COLS) {
                if ((rowBits & (1u16 << col)) != 0) {
                    let cell = layout.rect(col, row, 1, 1)
                    if (intersects(cell, rect)) {
                        UIRectFill(cell)
                    }
                }
            }
        }
    }
}
