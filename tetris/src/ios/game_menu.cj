features {os.ios}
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

    /**
     * Fit the visible menu to the safe area.
     */
    public override func layoutSubviews(): Unit {
        super.layoutSubviews()
        let safe = safeArea(this)
        let area = BoardRect(safe.origin.x, safe.origin.y, safe.size.width, safe.size.height)
        let layout = MenuLayout(area, controls.size, title: card.hidden, hasDetail: !detail.hidden)
        if (card.hidden) {
            backdrop.layout(bounds)
            logo.layout(safe, midY: layout.logoY)
        } else {
            card.layer.frame = cgRect(layout.card)
            title.layer.frame = cgRect(layout.heading)
            if (!detail.hidden) { detail.layer.frame = cgRect(layout.detail) }
        }
        for (i in 0..controls.size) {
            controls[i].layer.frame = cgRect(layout.buttons[i])
        }
    }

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

    private let backdrop = TitleBackdrop()
    private let logo = GameLogo()
    private let card = UIView()
    private let title = label("", 27.0)
    private let detail = label("", 17.0)
    private var controls: Array<GameButton> = []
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
        let font = gameFont(logoSize(area.size.width, limit: 112.0))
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
