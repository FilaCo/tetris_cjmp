features {os.android}
package tetris

@When[os == "Linux"]
import java.lang.*
import tetris.ui.*
@When[os == "Linux"]
import tetris.ui.StringBuilder as JavaStringBuilder

@When[os == "Linux"]
func caption(value: String): CharSequence {
    JavaStringBuilder(JString(value))
}

// Android represents ARGB colors as signed Java ints.
private func argb(bits: Int64): Int32 {
    Int32(if (bits > 0x7fffffff) { bits - 0x100000000 } else { bits })
}

let PLUM = argb(0xff514763)
let FIELD = argb(0xff352f46)
let PANEL = argb(0xff695d80)
let CREAM = argb(0xfffff3df)
let MINT = argb(0xffa8dfc3)
let LILAC = argb(0xffc9b6e9)
let PEACH = argb(0xfff5c98f)
let SHADE = argb(0xb8211a33)

@When[os == "Linux"]
class AndroidControls {
    let context: Context
    let density: Float32
    let font: ?Typeface
    let metrics: DisplayMetrics

    init(ctx: Context) {
        context = ctx
        metrics = ctx.getResources().getOrThrow().getDisplayMetrics().getOrThrow()
        density = metrics.density
        font = Typeface.createFromAsset(ctx.getAssets(), JString("PlumArcade.ttf"))
    }

    func dp(n: Int32): Int32 { Int32(Float32(n) * density + 0.5) }

    func rounded(color: Int32, radius: Int32) {
        let shape = GradientDrawable()
        shape.setColor(color)
        shape.setCornerRadius(Float32(dp(radius)))
        shape
    }

    func button(value: String, color: Int32, listener: View_OnClickListener, id: Int32) {
        let b = Button(context)
        b.setBackground(rounded(color, 16))
        b.setTextColor(FIELD)
        b.setTypeface(font)
        b.setTextSize(20.0)
        b.setText(caption(value))
        b.setPadding(dp(6), 0, dp(6), 0)
        b.setId(id)
        b.setOnClickListener(listener)
        b.setElevation(Float32(dp(4)))
        b
    }

    func control(card: LinearLayout, value: String, color: Int32, listener: View_OnClickListener, id: Int32) {
        let params = LinearLayout_LayoutParams(-1, dp(54))
        params.topMargin = dp(14)
        card.addView(button(value, color, listener, id), params)
    }

    func label(card: LinearLayout, value: String, size: Int32) {
        let v = TextView(context)
        v.setText(caption(value))
        v.setTextSize(Float32(size))
        v.setTextColor(CREAM)
        v.setTypeface(if (size == 17) { Typeface.DEFAULT } else { font })
        v.setGravity(Gravity.CENTER)
        v.setPadding(dp(8), dp(8), dp(8), dp(8))
        card.addView(v, -1, -2)
    }

    func menu(parent: FrameLayout, heading: String, overlay: Bool) {
        let scroll = ScrollView(context)
        scroll.setFillViewport(true)
        if (!heading.isEmpty()) { scroll.setBackgroundColor(SHADE) }
        parent.addView(scroll, -1, -1)
        let center = FrameLayout(context)
        scroll.addView(center, -1, -2)
        let card = LinearLayout(context)
        card.setOrientation(LinearLayout.VERTICAL)
        if (overlay) {
            card.setBackground(rounded(PANEL, 24))
            card.setElevation(Float32(dp(5)))
        }
        card.setPadding(dp(20), dp(24), dp(20), dp(28))
        center.addView(card, FrameLayout_LayoutParams(-1, -2, Gravity.CENTER))
        if (!heading.isEmpty()) { label(card, heading, 28) }
        card.setAlpha(0.0)
        card.animate()?.alpha(1.0)?.setDuration(160)
        card
    }

    func logo(card: LinearLayout) {
        let title = LinearLayout(context)
        title.setGravity(Gravity.CENTER)
        title.setContentDescription(caption("Tetris"))
        title.setPadding(0, 0, 0, dp(52))
        card.addView(title)
        let colors = [PEACH, MINT, LILAC]
        let letters = ["T", "E", "T", "R", "I", "S"]
        for (i in 0..letters.size) {
            let letter = TextView(context)
            letter.setTypeface(font)
            letter.setTextSize(0, min(Float32(dp(74)), Float32(metrics.widthPixels) / 5.2))
            letter.setShadowLayer(Float32(dp(1)), 0.0, Float32(dp(4)), 0x42000000)
            letter.setTextColor(colors[i % 3])
            letter.setText(caption(letters[i]))
            title.addView(letter)
        }
    }
}
