features {os.android}
package tetris

import tetris.game.*
import tetris.binding.*
import tetris.ui.*
import java.lang.*

class GamePainter {

    GamePainter(private let ui: AndroidControls) {
        grid.setColor(color(CREAM, alpha: GRID_ALPHA))
        let assets = ui.context.getAssets().getOrThrow()
        tiles = Array<TileImage>(TILE_NAMES.size) { i =>
            let stream = assets.open(JString("${TILE_NAMES[i]}.png")).getOrThrow()
            try {
                TileImage(BitmapFactory.decodeStream(stream).getOrThrow())
            } finally {
                stream.close()
            }
        }
    }

    func drawTitle(c: Canvas, title: TitleLayout) {
        brush.setAlpha(Int32(TITLE_ALPHA * 255.0 + 0.5))
        for ((kind, area) in title.tiles) {
            image(c, area, kind)
        }
        brush.setAlpha(255)
    }

    func drawPreview(c: Canvas, preview: Preview, w: Int32, h: Int32) {
        let scale = Float64(ui.density)
        let area = BoardRect(0.0, 0.0, Float64(w) / scale, Float64(h) / scale)
        preview.draw(area) { _, frame => image(c, frame, preview.kind) }
    }

    func resizeBoard(w: Int32, h: Int32) {
        clip.reset()
        clip.addRoundRect(0.0, 0.0, Float32(w), Float32(h), px(FIELD_RADIUS), px(FIELD_RADIUS), Path_Direction.CW)
    }

    func drawBoard(c: Canvas, board: BoardRenderer, w: Int32, h: Int32) {
        c.save()
        c.clipPath(clip)
        brush.setColor(color(CREAM))

        let canvas = pixelCanvas(
            { l, t, r, b => c.drawRect(l, t, r, b, grid) },
            { l, t, r, b, kind, flash => tile(c, l, t, r, b, kind, flash: flash) }
        )
        board.drawPixels(canvas, w, h, ui.density)
        c.restore()
    }

    private let tiles: Array<TileImage>
    private let brush = Paint(Paint.ANTI_ALIAS_FLAG | Paint.FILTER_BITMAP_FLAG)
    private let rect = RectF()
    private let clip = Path()
    private let grid = Paint(Paint.ANTI_ALIAS_FLAG)

    private func px(n: Float64) { Float32(n) * ui.density }

    private func image(c: Canvas, area: BoardRect, kind: CellKind) {
        rect.set(px(area.x), px(area.y), px(area.x + area.width), px(area.y + area.height))
        c.drawBitmap(tiles[tileIndex(kind)].bitmap, None, rect, brush)
    }

    private func tile(c: Canvas, x: Float32, y: Float32, r: Float32, b: Float32, kind: CellKind, flash!: Bool) {
        rect.set(x, y, r, b)
        if (flash) { c.drawRect(rect, brush) }
        else { c.drawBitmap(tiles[tileIndex(kind)].bitmap, None, rect, brush) }
    }
}

private struct TileImage {
    TileImage(let bitmap: Bitmap) {}
}
