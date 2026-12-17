features {user.tetris.apple, os.ios}
package tetris

import tetris.ui.*
import tetris.game.CellKind
import objc.lang.*
import tetris.foundation.*

/**
 * Displays the game's menus and confirmation dialogs.
 */
@ObjC
class GameMenu <: UIView {
    /**
     * Creates the menu on its title screen.
     */
    public init() {
        super(CGRect())
        clipsToBounds = true
        accessibilityViewIsModal = true
        addSubview(backdrop)
        addSubview(logo)
        style(card, Theme.panel, 28.0)
        addSubview(card)
        card.addSubview(title)
        card.addSubview(detail)
        detail.numberOfLines = 0
    }

    private let backdrop = TitleBackdrop()
    private let logo = GameLogo()
    private let card = UIView()
    private let title = label("", 27.0)
    private let detail = label("", 17.0)
    private var controls: Array<GameButton> = []

    func unbind() {
        for (button in controls) {
            button.unbind()
        }
    }

    func updateLabels(content: MenuContent) {
        for (i in 0..controls.size) {
            controls[i].setTitle(content.buttons[i].title)
        }
    }

    func show(content: MenuContent, send: (MenuAction) -> Unit) {
        unbind()
        for (button in controls) {
            button.removeFromSuperview()
        }
        let isTitle = content.title.isEmpty()
        hidden = false
        backgroundColor = if (isTitle) { Theme.plum } else { Theme.dim }
        card.hidden = isTitle
        backdrop.hidden = !isTitle
        logo.hidden = !isTitle
        title.text = NSString(content.title)
        detail.hidden = content.detail.isEmpty()
        detail.text = NSString(content.detail)
        detail.font = if (content.result) { gameFont(24.0) } else { UIFont.systemFontOfSizeWeight(16.0, 0.12) }
        controls = Array(content.buttons.size, { i =>
            let item = content.buttons[i]
            let button = GameButton(item.title, Theme.rgb(item.color))
            button.bind { => send(item.action) }
            if (isTitle) { addSubview(button) } else { card.addSubview(button) }
            button
        })
        setNeedsLayout()
    }

    /**
     * Fit the visible menu to the safe area.
     */
    public override func layoutSubviews(): Unit {
        super.layoutSubviews()
        let safe = safeArea(this)
        let w = safe.size.width
        let h = safe.size.height
        let mid = safe.origin.y + h / 2.0
        let width = min(340.0, max(0.0, w - 40.0))
        let button = width - 48.0
        let x = safe.origin.x + (w - button) / 2.0

        if (card.hidden) {
            backdrop.layout(bounds)
            logo.layout(safe, midY: mid - min(112.0, h * 0.16))
            let gap = min(74.0, h / 6.0)
            let size = min(58.0, gap - 8.0)
            for (i in 0..controls.size) {
                controls[i].layer.frame = box(x: x, y: mid + gap * Float64(i), width: button, height: size)
            }
            return
        }

        let helpVisible = controls.size == 1 && !detail.hidden
        let height = if (controls.size > 3) { min(368.0, h) } else if (helpVisible) { 394.0 } else { 320.0 }
        card.layer.frame = box(x: x - 24.0, y: mid - height / 2.0, width: width, height: height)
        title.layer.frame = box(x: 20.0, y: 22.0, width: width - 40.0, height: 46.0)
        if (controls.isEmpty()) { return }
        if (detail.hidden) {
            let spacing = (height - 92.0) / Float64(controls.size)
            for (i in 0..controls.size) {
                controls[i].layer.frame = box(x: 24.0, y: 80.0 + Float64(i) * spacing,
                    width: button, height: min(52.0, spacing - 10.0))
            }
            return
        }

        detail.layer.frame = if (helpVisible) {
            box(x: 16.0, y: 74.0, width: width - 32.0, height: height - 172.0)
        } else {
            box(x: 16.0, y: 86.0, width: width - 32.0, height: 52.0)
        }
        for (i in 0..controls.size) {
            let y = height - 80.0 - 70.0 * Float64(controls.size - 1 - i)
            controls[i].layer.frame = box(x: 24.0, y: y, width: button, height: 52.0)
        }
    }
}

/**
 * A single baseline and the display font's own letter spacing keep the title compact.
 */
@ObjC
private class GameLogo <: UIView {
    /**
     * Creates the title lettering.
     */
    public init() { this(makeLetters()) }

    func layout(area: CGRect, midY!: Float64) {
        let font = gameFont(min(112.0, area.size.width / 5.2))
        var width = 0.0
        var height = 0.0
        for (letter in letters) {
            letter.font = font
            letter.sizeToFit()
            let size = letter.bounds.size
            letter.layer.frame = box(x: width, y: 0.0, width: size.width, height: size.height)
            width += size.width
            height = max(height, size.height)
        }
        let x = area.origin.x + (area.size.width - width) / 2.0
        layer.frame = box(x: x, y: midY - height / 2.0, width: width, height: height)
    }

    private static func makeLetters() {
        Array(LOGO.size, { i =>
            let (char, color) = LOGO[i]
            label(char, 72.0, color: Theme.rgb(color))
        })
    }

    private GameLogo(private let letters: Array<UILabel>) {
        super(CGRect())
        isAccessibilityElement = true
        accessibilityLabel = NSString("Tetris")
        shadow(this, opacity: 0.26)
        for (letter in letters) {
            addSubview(letter)
        }
    }
}

/**
 * Faint blocks at the outer edges of the title screen.
 */
@ObjC
private class TitleBackdrop <: UIView {
    /**
     * Creates the decorative tiles.
     */
    public init() {
        this(TitleLayout(0.0, 0.0).tiles)
    }

    func layout(area: CGRect) {
        layer.frame = area
        let layout = TitleLayout(area.size.width, area.size.height)
        for (i in 0..tiles.size) {
            tiles[i].layer.frame = cgRect(layout.tiles[i][1])
        }
    }

    private let tiles: Array<UIImageView>

    private init(items: Array<(CellKind, BoardRect)>) {
        super(CGRect())
        tiles = Array(items.size, { i => UIImageView(tileFor(items[i][0])) })
        userInteractionEnabled = false
        accessibilityElementsHidden = true
        alpha = TITLE_ALPHA
        for (tile in tiles) {
            addSubview(tile)
        }
    }
}
