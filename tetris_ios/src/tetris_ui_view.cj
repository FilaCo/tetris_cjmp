package tetris_ios

import objc.lang.*
import tetris.{GameSession, GameAction}
import tetris_ios.foundation.{UIView, CGRect, UIColor, UIRectFill}

@ObjC
public class TetrisUIView <: UIView {
    public init() {
        this(CGRect())
    }

    @ForeignName["initWithFrame:"]
    public init(frame: CGRect) {
        this(frame, GameSession(), Array(20, repeat: 0))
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

    public override func drawRect(rect: CGRect): Unit {
        let cellSize = min(bounds.size.width / 10.0, bounds.size.height / 20.0)
        let boardX = bounds.origin.x + (bounds.size.width - 10.0 * cellSize) / 2.0
        let boardY = bounds.origin.y + (bounds.size.height - 20.0 * cellSize) / 2.0

        UIColor.blackColor.setFill()
        UIRectFill(rect)

        var cell = CGRect()
        cell.size.width = cellSize
        cell.size.height = cellSize

        UIColor.whiteColor.setFill()
        for (row in 0..boardBuf.size) {
            let rowBits = boardBuf[row]
            if (rowBits == 0) {
                continue
            }

            cell.origin.y = boardY + Float64(row) * cellSize
            for (col in 0..10) {
                if ((rowBits & (1u16 << col)) == 0) {
                    continue
                }

                cell.origin.x = boardX + Float64(col) * cellSize
                UIRectFill(cell)
            }
        }
    }
}
