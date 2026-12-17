features {user.tetris.apple, os.ios}
package tetris

import objc.lang.*
import tetris.foundation.*

/**
 * Shared palette for the board, cards and controls.
 */
class Theme {
    static let plum = rgb(0x514763)
    static let field = rgb(0x352F46)
    static let panel = rgb(0x695D80)
    static let cream = rgb(0xFFF3DF)
    static let mint = rgb(0xA8DFC3)
    static let lilac = rgb(0xC9B6E9)
    static let peach = rgb(0xF5C98F)
    static let grid = cream.colorWithAlphaComponent(0.055)
    static let dim = UIColor.colorWithRedGreenBlueAlpha(0.13, 0.1, 0.2, 0.72)

    private static func rgb(hex: Int64) {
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
        style(this, color, 17.0)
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
