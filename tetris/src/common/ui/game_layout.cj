@NonProduct
features {}
package tetris.ui

import tetris.game.*

private const HEADER = 88.0
private const GAP = 8.0
private const RIM = 5.0

/**
 * Frames relative to the available content area in points or dp.
 */
protected struct GameLayout {
    protected let board: BoardRect
    protected let rim: BoardRect
    protected let scoreCaption: BoardRect
    protected let score: BoardRect
    protected let nextCaption: BoardRect
    protected let pause: BoardRect

    protected init(w: Float64, h: Float64) {
        let aspect = Float64(HEIGHT) / Float64(WIDTH)
        let width = larger(0.0, smaller(w - 26.0, (h - HEADER - 28.0) / aspect))
        let height = width * aspect
        let x = (w - width) / 2.0
        let y = (h - height + HEADER) / 2.0
        let sky = BoardLayout.skylineHeight(width)
        board = BoardRect(x, y - sky, width, height + sky)
        rim = BoardRect(x - RIM, y - sky - RIM, width + 2.0 * RIM, height + sky + 2.0 * RIM)

        // On short screens the header can extend beyond the board.
        let row = larger(width, smaller(320.0, w - 32.0))
        let left = (w - row) / 2.0
        let top = y - HEADER
        let count = Float64(PREVIEW_COUNT)
        let side = smaller(48.0, row / 7.0)
        let strip = count * side + (count - 1.0) * GAP
        let start = (w - strip) / 2.0 + 16.0
        let scoreWidth = larger(0.0, start - left - GAP)
        scoreCaption = BoardRect(left, top, scoreWidth, 18.0)
        score = BoardRect(left, top + 20.0, scoreWidth, side)
        nextCaption = BoardRect(start, top, strip, 18.0)
        pause = BoardRect(left + row - PAUSE_SIZE, top + 20.0 + (side - PAUSE_SIZE) / 2.0,
            PAUSE_SIZE, PAUSE_SIZE)
    }

    protected func preview(index: Int64) {
        let side = score.height
        BoardRect(nextCaption.x + Float64(index) * (side + GAP), score.y, side, side)
    }
}
