features {os.android}
package tetris

import java.lang.*
import tetris.binding.*
import tetris.ui.*
import tetris.binding.StringBuilder as JavaStringBuilder

private const MENU_FADE_MS = 160i64
private const OPAQUE_ALPHA = 255.0

class AndroidControls {
    let density: Float32
    let font: ?Typeface

    AndroidControls(let context: Context) {
        metrics = context.getResources().getOrThrow().getDisplayMetrics().getOrThrow()
        density = metrics.density
        font = Typeface.createFromAsset(context.getAssets(), JString("PlumArcade.ttf"))
    }

    func dp(n: Int32): Int32 { Int32(Float32(n) * density + 0.5) }

    func button(value: String, color: Int32, listener: View_OnClickListener, id: Int32) {
        let b = Button(context)
        b.setBackground(rounded(color, Int32(BUTTON_RADIUS)))
        b.setTextColor(fieldColor)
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
        let params = LinearLayout_LayoutParams(-1, dp(ScrollMenuLayout.buttonHeight))
        params.topMargin = dp(ScrollMenuLayout.buttonGap)
        card.addView(button(value, color, listener, id), params)
    }

    func label(card: LinearLayout, value: String, size: Int32) {
        let v = TextView(context)
        v.setText(caption(value))
        v.setTextSize(Float32(size))
        v.setTextColor(color(CREAM))
        v.setTypeface(if (size == 17) { Typeface.DEFAULT } else { font })
        v.setGravity(Gravity.CENTER)
        v.setPadding(dp(8), dp(8), dp(8), dp(8))
        card.addView(v, -1, -2)
    }

    func menu(parent: FrameLayout, heading: String, overlay!: Bool) {
        let scroll = ScrollView(context)
        scroll.setFillViewport(true)
        if (!heading.isEmpty()) { scroll.setBackgroundColor(color(SHADE, alpha: SHADE_ALPHA)) }
        parent.addView(scroll, -1, -1)
        let center = FrameLayout(context)
        scroll.addView(center, -1, -2)
        let card = LinearLayout(context)
        card.setOrientation(LinearLayout.VERTICAL)
        if (overlay) {
            card.setBackground(rounded(color(PANEL), 24))
            card.setElevation(Float32(dp(5)))
        }
        card.setPadding(dp(20), dp(24), dp(20), dp(28))
        center.addView(card, FrameLayout_LayoutParams(-1, -2, Gravity.CENTER))
        if (!heading.isEmpty()) { label(card, heading, 28) }
        card.setAlpha(0.0)
        card.animate()?.alpha(1.0)?.setDuration(MENU_FADE_MS)
        card
    }

    func logo(card: LinearLayout) {
        let title = LinearLayout(context)
        title.setGravity(Gravity.CENTER)
        title.setContentDescription(caption("Tetris"))
        title.setPadding(0, 0, 0, dp(ScrollMenuLayout.logoGap))
        card.addView(title)
        for ((char, rgb) in LOGO) {
            let letter = TextView(context)
            letter.setTypeface(font)
            letter.setTextSize(0, Float32(logoSize(Float64(metrics.widthPixels), limit: Float64(dp(74)))))
            letter.setShadowLayer(Float32(dp(1)), 0.0, Float32(dp(4)), 0x42000000)
            letter.setTextColor(color(rgb))
            letter.setText(caption(char))
            title.addView(letter)
        }
    }

    private let fieldColor = color(FIELD)
    private let metrics: DisplayMetrics

    private func rounded(color: Int32, radius: Int32) {
        let shape = GradientDrawable()
        shape.setColor(color)
        shape.setCornerRadius(Float32(dp(radius)))
        shape
    }
}

func caption(value: String): CharSequence {
    JavaStringBuilder(JString(value))
}

func color(rgb: Int64, alpha!: Float64 = 1.0) {
    argb((Int64(alpha * OPAQUE_ALPHA + 0.5) << 24) | rgb)
}

/**
 * Android represents ARGB colors as signed Java ints.
 */
private func argb(bits: Int64): Int32 {
    Int32(if (bits > 0x7fffffff) { bits - 0x100000000 } else { bits })
}
