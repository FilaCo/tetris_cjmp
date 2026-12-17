@NonProduct
features {}
package tetris.ui

/**
 * Centre a menu within the viewport while keeping a minimum outer margin.
 */
protected const func menuInset(width: Float64, limit!: Float64, margin!: Float64) {
    larger(margin, (width - limit) / 2.0)
}

protected const func logoSize(width: Float64, limit!: Float64) {
    smaller(limit, width / 5.2)
}

/**
 * Metrics for a scrolling menu whose labels use native text measurement.
 */
protected struct ScrollMenuLayout {
    protected static const margin = 16i32
    protected static const buttonHeight = 54i32
    protected static const buttonGap = 14i32
    protected static const logoGap = 52i32

    protected static func inset(width: Float64) {
        menuInset(width, limit: 344.0, margin: Float64(margin))
    }
}

/**
 * Fixed frames in points. Card children use local coordinates, title buttons use the safe area.
 */
protected struct MenuLayout {
    protected let card: BoardRect
    protected let heading: BoardRect
    protected let detail: BoardRect
    protected let logoY: Float64
    protected let buttons: Array<BoardRect>

    protected init(area: BoardRect, count: Int64, title!: Bool, hasDetail!: Bool) {
        let mid = area.y + area.height / 2.0
        let inset = menuInset(area.width, limit: 340.0, margin: 20.0)
        let width = larger(0.0, area.width - 2.0 * inset)
        let button = larger(0.0, width - 48.0)
        let help = count == 1 && hasDetail
        let height = if (count > 3) { smaller(368.0, area.height) } else if (help) { 394.0 } else { 320.0 }
        card = BoardRect(area.x + inset, mid - height / 2.0, width, height)
        heading = BoardRect(20.0, 22.0, larger(0.0, width - 40.0), 46.0)
        detail = BoardRect(16.0, if (help) { 74.0 } else { 86.0 }, larger(0.0, width - 32.0),
            if (help) { height - 172.0 } else { 52.0 })
        logoY = mid - smaller(112.0, area.height * 0.16)
        let gap = smaller(74.0, area.height / 6.0)
        let x = area.x + (area.width - button) / 2.0
        buttons = Array(count, { i =>
            if (title) {
                BoardRect(x, mid + gap * Float64(i), button, larger(0.0, smaller(58.0, gap - 8.0)))
            } else if (hasDetail) {
                BoardRect(24.0, height - 80.0 - 70.0 * Float64(count - 1 - i), button, 52.0)
            } else {
                let spacing = (height - 92.0) / Float64(count)
                BoardRect(24.0, 80.0 + Float64(i) * spacing, button, larger(0.0, smaller(52.0, spacing - 10.0)))
            }
        })
    }
}
