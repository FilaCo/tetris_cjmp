features {os.android}
package tetris

import tetris.game.*
import tetris.ui.*
@When[os == "Linux"]
import java.lang.*

@When[os == "Linux"]
private struct TileImage {
    TileImage(let bitmap: Bitmap) {}
}

@When[os == "Linux"]
class GamePainter {
    private let ui: AndroidControls
    private let tiles: Array<TileImage>
    private let brush = Paint(Paint.ANTI_ALIAS_FLAG | Paint.FILTER_BITMAP_FLAG)
    private let rect = RectF()
    private let clip = Path()
    private let renderer = BoardRenderer()
    private let offsets = Array<Int64>(TILES_PER_PIECE, repeat: 0)
    private var width = 0i32
    private var height = 0i32
    private var fieldHeight = 0i32
    private var left = 0i32
    var fieldWidth = 0i32
    var top = 0i32

    init(controls: AndroidControls) {
        ui = controls
        let assets = controls.context.getAssets().getOrThrow()
        let names = ["i", "o", "t", "s", "z", "j", "l"]
        tiles = Array<TileImage>(names.size) { i =>
            let stream = assets.open(JString("tile_${names[i]}.png")).getOrThrow()
            try {
                TileImage(BitmapFactory.decodeStream(stream).getOrThrow())
            } finally {
                stream.close()
            }
        }
    }

    func resize(w: Int32, h: Int32) {
        width = w
        height = h
        fieldWidth = max(0i32, min(w - ui.dp(26), (h - ui.dp(116)) / 2))
        fieldHeight = Int32(Float32(fieldWidth) * 2.02 + 0.5)
        left = (w - fieldWidth) / 2
        top = (h + ui.dp(88)) / 2 + fieldWidth - fieldHeight
    }

    private func dp(n: Int32) { Float32(ui.dp(n)) }

    private func box(c: Canvas, x: Float32, y: Float32, w: Float32, h: Float32, radius: Int32, color: Int32) {
        brush.setColor(color)
        c.drawRoundRect(x, y, x + w, y + h, dp(radius), dp(radius), brush)
    }

    private func text(c: Canvas, value: String, x: Float32, y: Float32, size: Int32, color: Int32) {
        brush.setTypeface(ui.font)
        brush.setTextAlign(Paint_Align.CENTER)
        brush.setTextSize(dp(size))
        brush.setColor(color)
        c.drawText(JString(value), x, y, brush)
    }

    private func decoration(c: Canvas, index: Int64, x: Float32, y: Float32, side: Float32, mask: Int64) {
        for (i in 0..16) {
            if ((mask & (1i64 << i)) == 0) { continue }
            let px = x + Float32(i % 4) * side
            let py = y + Float32(i / 4) * side
            rect.set(px, py, px + side, py + side)
            c.drawBitmap(tiles[index].bitmap, None, rect, brush)
        }
    }

    func draw(c: Canvas, game: GameSession, screen: MenuState) {
        match (screen) {
            case Title =>
                let w = Float32(width)
                let h = Float32(height)
                let side = min(dp(46), min(w * 0.085, h * 0.048))
                brush.setAlpha(74)
                decoration(c, 2, -0.45 * side, h * 0.12, side, 0x27)
                decoration(c, 1, w - 2.4 * side, h * 0.055, side, 0x33)
                decoration(c, 3, 0.55 * side, h - 2.4 * side, side, 0x36)
                decoration(c, 6, w - 1.65 * side, h - 3.5 * side, side, 0x311)
                brush.setAlpha(255)
                return
            case Help | Settings => return
            case _ => ()
        }
        if (fieldWidth <= 0) { return }
        let mid = Float32(width / 2)
        let x = Float32(left)
        let y = Float32(top)
        let fw = Float32(fieldWidth)
        let fh = Float32(fieldHeight)
        text(c, "SCORE", mid - dp(112), y - dp(69), 14, LILAC)
        text(c, game.score.toString(), mid - dp(112), y - dp(29), 26, CREAM)
        text(c, "NEXT", mid + dp(12), y - dp(69), 14, LILAC)
        for (i in 0..PREVIEW_COUNT) {
            box(c, mid + dp((Int32(i) - 1) * 52 - 11), y - dp(61), dp(46), dp(46), 12, PANEL)
        }
        let rim = dp(5)
        box(c, x - rim, y - rim, fw + 2.0 * rim, fh + 2.0 * rim, 16, PANEL)
        box(c, x, y, fw, fh, 11, FIELD)
        c.save()
        c.translate(x, y)
        clip.reset()
        clip.addRoundRect(0.0, 0.0, fw, fh, dp(11), dp(11), Path_Direction.CW)
        c.clipPath(clip)
        let canvas = BoardCanvas(
            { l, t, r, b =>
                brush.setColor(0x0efff3dfi32)
                c.drawRect(l, t, r, b, brush)
            },
            { l, t, r, b, kind, flash => tile(c, l, t, r, b, kind, flash) }
        )
        renderer.draw(canvas, game, fieldWidth, fieldHeight, ui.density)
        c.restore()
        for (i in 0..PREVIEW_COUNT) {
            let (kind, mask) = game.preview(i)
            unpackTiles(mask, into: offsets)
            let (cx, cy) = previewCenter(offsets)
            for (p in offsets) {
                let px = mid + dp((Int32(i) - 1) * 52 + 12) + Float32(Float64(p % 4) - cx) * dp(10)
                let py = y - dp(38) + Float32(Float64(p / 4) - cy) * dp(10)
                tile(c, px, py, px + dp(10), py + dp(10), kind, false)
            }
        }
    }

    private func tile(c: Canvas, x: Float32, y: Float32, r: Float32, b: Float32, kind: CellKind, flash: Bool) {
        rect.set(x, y, r, b)
        brush.setColor(CREAM)
        if (flash) { c.drawRect(rect, brush) }
        else { c.drawBitmap(tiles[tileIndex(kind)].bitmap, None, rect, brush) }
    }
}
