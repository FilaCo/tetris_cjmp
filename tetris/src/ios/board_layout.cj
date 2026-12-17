features {user.tetris.apple, os.ios}
package tetris

import tetris.ui.*
import tetris.foundation.{CGRect, UIView}

func boardLayout(area: CGRect) {
    BoardLayout(area.origin.x, area.origin.y, area.size.width, area.size.height)
}

func cgRect(rect: BoardRect) {
    box(x: rect.x, y: rect.y, width: rect.width, height: rect.height)
}

/**
 * UIKit frame in points.
 */
func box(x!: Float64, y!: Float64, width!: Float64, height!: Float64) {
    var rect = CGRect()
    rect.origin.x = x
    rect.origin.y = y
    rect.size.width = width
    rect.size.height = height
    rect
}

func safeArea(view: UIView) {
    let inset = view.safeAreaInsets
    box(
        x: inset.left, y: inset.top,
        width: view.bounds.size.width - inset.left - inset.right,
        height: view.bounds.size.height - inset.top - inset.bottom
    )
}
