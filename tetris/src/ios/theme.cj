features {user.tetris.apple, os.ios}
package tetris

import objc.lang.*
import tetris.ui.*
import tetris.foundation.*

/**
 * Shared palette for the board, cards and controls.
 */
class Theme {
    static let plum = rgb(PLUM)
    static let field = rgb(FIELD)
    static let panel = rgb(PANEL)
    static let cream = rgb(CREAM)
    static let mint = rgb(MINT)
    static let lilac = rgb(LILAC)
    static let peach = rgb(PEACH)
    static let grid = cream.colorWithAlphaComponent(GRID_ALPHA)
    static let dim = rgb(SHADE).colorWithAlphaComponent(SHADE_ALPHA)

    static func rgb(hex: Int64) {
        UIColor.colorWithRedGreenBlueAlpha(Float64(hex >> 16) / 255.0,
            Float64((hex >> 8) & 255) / 255.0, Float64(hex & 255) / 255.0, 1.0)
    }
}

/**
 * Reusable game control. Detach handlers when leaving the window.
 */
@ObjC
class GameButton <: UIButton {
    init(title: String, color: UIColor) {
        super(CGRect())
        style(this, color, BUTTON_RADIUS)
        setTitleForState(NSString(title), UIControlStateNormal)
        setTitleColorForState(Theme.field, UIControlStateNormal)
        titleLabel?.font = gameFont(21.0)
        titleLabel?.adjustsFontSizeToFitWidth = true
        setTitleColorForState(Theme.panel, UIControlStateHighlighted)
    }

    func setTitle(text: String) {
        setTitleForState(NSString(text), UIControlStateNormal)
    }

    func bind(run: () -> Unit) {
        unbind()
        let block = ObjCBlock({ _: ?UIAction => run() })
        actionKeepAlive = block
        let action = UIAction.actionWithHandler(block)
        addActionForControlEvents(action, UIControlEventTouchUpInside)
        handler = action
    }

    func unbind() {
        if (let Some(action) <- handler) {
            removeActionForControlEvents(action, UIControlEventTouchUpInside)
            handler = None
            actionKeepAlive = None
        }
    }

    private var handler: ?UIAction = None

    /**
     * Keep the Cangjie wrapper alive until unbind (docs/sdk-issues.md).
     */
    private var actionKeepAlive: ?ObjCBlock<(?UIAction) -> Unit> = None
}

/**
 * Display capitals and fixed-width digits from the app bundle.
 */
func gameFont(size: Float64) {
    UIFont.fontWithNameSize(NSString("PlumArcade-Regular"), size) ?? UIFont.systemFontOfSizeWeight(size, 0.56)
}

/**
 * Centred game text.
 */
func label(title: String, size: Float64, color!: UIColor = Theme.cream) {
    let view = UILabel()
    // Layout sets layer.frame directly, so redraw text when the label changes size.
    view.layer.needsDisplayOnBoundsChange = true
    view.text = NSString(title)
    view.font = gameFont(size)
    view.textColor = color
    view.textAlignment = NSTextAlignmentCenter
    view.adjustsFontSizeToFitWidth = true
    view.minimumScaleFactor = 0.5
    view
}

/**
 * Raised surface with a soft bottom edge.
 */
func style(view: UIView, color: UIColor, radius: Float64) {
    view.backgroundColor = color
    view.layer.cornerRadius = radius
    shadow(view, opacity: 0.23)
}

func shadow(view: UIView, opacity!: Float32) {
    var offset = CGSize()
    offset.height = 4.0
    view.layer.shadowOffset = offset
    view.layer.shadowRadius = 1.0
    view.layer.shadowOpacity = opacity
}
