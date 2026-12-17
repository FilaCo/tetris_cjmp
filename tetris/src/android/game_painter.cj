features {os.android}
package tetris

import tetris.game.*
import tetris.ui.*
import java.lang.*

class GamePainter {
    var layout = GameLayout(0.0, 0.0)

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

    func resize(w: Int32, h: Int32) {
        let width = Float64(w) / Float64(ui.density)
        let height = Float64(h) / Float64(ui.density)
        layout = GameLayout(width, height)
        title = TitleLayout(width, height)

        let fw = px(layout.board.width)
        let fh = px(layout.board.height)
        clip.reset()
        clip.addRoundRect(0.0, 0.0, fw, fh, px(FIELD_RADIUS), px(FIELD_RADIUS), Path_Direction.CW)
    }

    func draw(c: Canvas, game: GameSession, screen: MenuState) {
        match (screen) {
            case Title =>
                brush.setAlpha(Int32(TITLE_ALPHA * 255.0 + 0.5))
                for ((kind, area) in title.tiles) {
                    image(c, area, kind)
                }
                brush.setAlpha(255)
                return
            case Help | Settings => return
            case _ => ()
        }

        let board = layout.board
        if (board.width <= 0.0) { return }
        let fw = px(board.width)
        let fh = px(board.height)

        text(c, SCORE_LABEL, layout.scoreCaption, 14.0, LILAC)
        text(c, game.score.toString(), layout.score, 26.0, CREAM)
        text(c, NEXT_LABEL, layout.nextCaption, 14.0, LILAC)
        for (i in 0..PREVIEW_COUNT) {
            let area = layout.preview(i)
            box(c, area, PREVIEW_RADIUS, PANEL)
            let (kind, mask) = game.preview(i)
            unpackTiles(mask, into: offsets)
            let center = previewCenter(offsets)
            for (p in offsets) {
                image(c, previewTile(area, p, center), kind)
            }
        }

        box(c, layout.rim, RIM_RADIUS, PANEL)
        box(c, board, FIELD_RADIUS, FIELD)
        c.save()
        c.translate(px(board.x), px(board.y))
        c.clipPath(clip)
        brush.setColor(color(CREAM))

        let canvas = pixelCanvas(
            { l, t, r, b => c.drawRect(l, t, r, b, grid) },
            { l, t, r, b, kind, flash => tile(c, l, t, r, b, kind, flash: flash) }
        )
        renderer.draw(canvas, game, Int32(fw + 0.5), Int32(fh + 0.5), ui.density)
        c.restore()
    }

    private let tiles: Array<TileImage>
    private let brush = Paint(Paint.ANTI_ALIAS_FLAG | Paint.FILTER_BITMAP_FLAG)
    private let rect = RectF()
    private let clip = Path()
    private let renderer = BoardRenderer()
    private let offsets = Array<Int64>(TILES_PER_PIECE, repeat: 0)
    private var title = TitleLayout(0.0, 0.0)
    private let grid = Paint(Paint.ANTI_ALIAS_FLAG)

    private func px(n: Float64) { Float32(n) * ui.density }

    private func box(c: Canvas, area: BoardRect, radius: Float64, rgb: Int64) {
        brush.setColor(color(rgb))
        c.drawRoundRect(px(area.x), px(area.y), px(area.x + area.width), px(area.y + area.height),
            px(radius), px(radius), brush)
    }

    private func text(c: Canvas, value: String, area: BoardRect, size: Float64, rgb: Int64) {
        brush.setTypeface(ui.font)
        brush.setTextAlign(Paint_Align.CENTER)
        brush.setTextSize(px(size))
        brush.setColor(color(rgb))
        let baseline = area.y + area.height / 2.0 + size * 0.35
        c.drawText(JString(value), px(area.x + area.width / 2.0), px(baseline), brush)
    }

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
