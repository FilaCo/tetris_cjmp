features {user.tetris.apple, os.ios}
package tetris

import tetris.game.*
import tetris.ui.*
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
        this(
            CGRect(),
            play: GameButton("PLAY", Theme.mint),
            settings: GameButton("SETTINGS", Theme.peach),
            pauseSettings: GameButton("SETTINGS", Theme.lilac),
            drag: GameButton("", Theme.peach),
            hardDropSwipe: GameButton("", Theme.lilac),
            help: GameButton("HOW TO PLAY", Theme.lilac),
            back: GameButton("GOT IT", Theme.mint),
            resume: GameButton("RESUME", Theme.mint),
            again: GameButton("RESTART", Theme.peach),
            home: GameButton("MAIN MENU", Theme.lilac),
            backdrop: TitleBackdrop(),
            logo: GameLogo(),
            card: UIView(),
            title: label("", 27.0),
            detail: label("", 17.0),
            helpVisible: false
        )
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
            play.layer.frame = box(x: x, y: mid, width: button, height: size)
            help.layer.frame = box(x: x, y: mid + gap, width: button, height: size)
            settings.layer.frame = box(x: x, y: mid + gap * 2.0, width: button, height: size)
            return
        }

        let isPause = !pauseSettings.hidden
        let height = if (isPause) {
            min(368.0, h)
        } else if (helpVisible) {
            394.0
        } else {
            320.0
        }

        card.layer.frame = box(x: x - 24.0, y: mid - height / 2.0, width: width, height: height)
        title.layer.frame = box(x: 20.0, y: 22.0, width: width - 40.0, height: 46.0)

        if (isPause || !drag.hidden) {
            let controls = if (isPause) {
                [resume, pauseSettings, again, home]
            } else {
                [drag, hardDropSwipe, back]
            }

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
        back.layer.frame = box(x: 24.0, y: height - 80.0, width: button, height: 52.0)
        again.layer.frame = box(x: 24.0, y: 162.0, width: button, height: 52.0)
        home.layer.frame = box(
            x: 24.0, y: if (back.hidden) { 232.0 } else { 162.0 },
            width: button, height: 52.0
        )
    }

    func showTitle() {
        setNeedsLayout()
        hidden = false
        backgroundColor = Theme.plum
        card.hidden = true
        backdrop.hidden = false
        logo.hidden = false
        play.hidden = false
        help.hidden = false
        settings.hidden = false
    }

    func showHelp(options: GameSettings) {
        showCard("HOW TO PLAY", helpVisible: true)
        back.setTitle("GOT IT")
        detail.font = UIFont.systemFontOfSizeWeight(16.0, 0.12)
        back.hidden = false

        let swipe = if (let Disabled <- options.flickMode) {
            ""
        } else {
            "\n\nSwipe down for an instant drop."
        }
        detail.text = NSString("Tap the left or right half of the screen\nto rotate in that direction.\n\nDrag sideways to move.\nDrag down to lower the piece.${swipe}")
    }

    func showSettings(options: GameSettings) {
        showCard("SETTINGS")
        detail.text = None
        back.setTitle("BACK")
        back.hidden = false
        drag.hidden = false
        hardDropSwipe.hidden = false
        updateSettings(options)
    }

    func updateSettings(options: GameSettings) {
        drag.setTitle(if (options.fullCell) { "DRAG  FULL CELL" } else { "DRAG  HALF CELL" })
        let mode = options.flickMode
        let value = if (let Disabled <- mode) { "OFF" } else { "${mode.millis} MS" }
        hardDropSwipe.setTitle("HARD DROP SWIPE  ${value}")
    }

    func showPause() {
        showCard("PAUSED")
        again.setTitle("RESTART")
        home.setTitle("MAIN MENU")
        pauseSettings.hidden = false
        resume.hidden = false
        again.hidden = false
        home.hidden = false
        detail.text = None
    }

    func showConfirmation(restart!: Bool) {
        showCard(if (restart) { "RESTART?" } else { "QUIT GAME?" })
        detail.font = UIFont.systemFontOfSizeWeight(16.0, 0.12)
        detail.text = NSString("Your current game will be lost.")
        back.setTitle("CANCEL")
        back.hidden = false
        if (restart) {
            again.setTitle("RESTART")
            again.hidden = false
        } else {
            home.setTitle("QUIT")
            home.hidden = false
        }
    }

    func showResult(points: Int64) {
        showCard("GAME OVER")
        again.setTitle("PLAY AGAIN")
        home.setTitle("MAIN MENU")
        detail.font = gameFont(24.0)
        again.hidden = false
        home.hidden = false
        detail.text = NSString("SCORE ${points}")
    }

    private GameMenu(
        frame: CGRect,
        let play!: GameButton,
        let settings!: GameButton,
        let pauseSettings!: GameButton,
        let drag!: GameButton,
        let hardDropSwipe!: GameButton,
        let help!: GameButton,
        let back!: GameButton,
        let resume!: GameButton,
        let again!: GameButton,
        let home!: GameButton,
        private let backdrop!: TitleBackdrop,
        private let logo!: GameLogo,
        private let card!: UIView,
        private let title!: UILabel,
        private let detail!: UILabel,
        private var helpVisible!: Bool
    ) {
        super(frame)
        clipsToBounds = true
        accessibilityViewIsModal = true

        addSubview(backdrop)
        addSubview(logo)
        addSubview(play)
        addSubview(help)
        addSubview(settings)

        style(card, Theme.panel, 28.0)
        addSubview(card)
        card.addSubview(title)
        card.addSubview(detail)
        detail.numberOfLines = 0
        card.addSubview(drag)
        card.addSubview(hardDropSwipe)
        card.addSubview(pauseSettings)
        card.addSubview(back)
        card.addSubview(resume)
        card.addSubview(again)
        card.addSubview(home)

        showTitle()
    }

    private func showCard(text: String, helpVisible!: Bool = false) {
        this.helpVisible = helpVisible
        setNeedsLayout()
        hidden = false
        backgroundColor = Theme.dim
        card.hidden = false
        title.text = NSString(text)
        for (child in [backdrop, logo, play, help, settings, resume, again, home, back,
            drag, hardDropSwipe, pauseSettings]) {
            child.hidden = true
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
        let chars = [("T", Theme.peach), ("E", Theme.mint), ("T", Theme.lilac),
            ("R", Theme.peach), ("I", Theme.mint), ("S", Theme.lilac)]
        Array(chars.size, { i =>
            let (char, color) = chars[i]
            label(char, 72.0, color: color)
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
    public init() { this(makeTiles()) }

    func layout(area: CGRect) {
        layer.frame = area
        let w = area.size.width
        let h = area.size.height
        let side = min(46.0, min(w * 0.085, h * 0.048))
        let origins = [(-0.45 * side, h * 0.12), (w - side * 2.4, h * 0.055),
            (side * 0.55, h - side * 2.4), (w - side * 1.65, h - side * 3.5)]
        for ((tile, group, offset) in tiles) {
            let (x, y) = origins[group]
            tile.layer.frame = box(
                x: x + Float64(offset % 4) * side, y: y + Float64(offset / 4) * side,
                width: side, height: side
            )
        }
    }

    private static func makeTiles() {
        let groups = [
            (CellKind.T, 0b0000_0000_0010_0111u16),
            (CellKind.O, 0b0000_0000_0011_0011u16),
            (CellKind.S, 0b0000_0000_0011_0110u16),
            (CellKind.L, 0b0000_0011_0001_0001u16)
        ]
        let offsets = Array(groups.size * TILES_PER_PIECE, repeat: 0)
        for (i in 0..groups.size) {
            unpackTiles(groups[i][1], into: offsets, start: i * TILES_PER_PIECE)
        }
        Array(offsets.size, { index =>
            let group = index / TILES_PER_PIECE
            let tile = UIImageView(tileFor(groups[group][0]))
            (tile, group, offsets[index])
        })
    }

    private TitleBackdrop(private let tiles: Array<(UIImageView, Int64, Int64)>) {
        super(CGRect())
        userInteractionEnabled = false
        accessibilityElementsHidden = true
        alpha = 0.29
        for ((tile, _, _) in tiles) {
            addSubview(tile)
        }
    }
}
