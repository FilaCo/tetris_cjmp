package tetris_ios

import objc.lang.*
import tetris.CellKind
import tetris_ios.foundation.*

/**
 * Shared menu surface for the title, help, pause and final score.
 */
@ObjC
class GameMenu <: UIView {
    let play = GameButton("PLAY", Theme.mint)
    let help = GameButton("HOW TO PLAY", Theme.lilac)
    let back = GameButton("GOT IT", Theme.mint)
    let resume = GameButton("RESUME", Theme.mint)
    let again = GameButton("RESTART", Theme.peach)
    let home = GameButton("MAIN MENU", Theme.lilac)

    public init() {
        super(CGRect())
        clipsToBounds = true
        accessibilityViewIsModal = true
        addSubview(backdrop.view)
        addSubview(logo.view)
        addSubview(play)
        addSubview(help)
        style(card, Theme.panel, 28.0)
        addSubview(card)
        card.addSubview(title)
        card.addSubview(detail)
        detail.numberOfLines = 0
        card.addSubview(back)
        card.addSubview(resume)
        card.addSubview(again)
        card.addSubview(home)
        showTitle()
    }

    func showTitle() {
        setNeedsLayout()
        hidden = false
        backgroundColor = Theme.plum
        card.hidden = true
        backdrop.view.hidden = false
        logo.view.hidden = false
        play.hidden = false
        help.hidden = false
    }

    func showHelp() {
        showCard("HOW TO PLAY", helpVisible: true)
        back.setTitle("GOT IT")
        detail.font = UIFont.systemFontOfSizeWeight(16.0, 0.12)
        back.hidden = false
        detail.text = NSString("Tap the left or right half of the screen\nto rotate in that direction.\n\nDrag sideways to move.\nDrag down to lower the piece.\n\nSwipe down for an instant drop.")
    }

    func showPause() {
        showCard("PAUSED")
        again.setTitle("RESTART")
        home.setTitle("MAIN MENU")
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
            play.layer.frame = box(x: x, y: mid + 8.0, width: button, height: 58.0)
            help.layer.frame = box(x: x, y: mid + 84.0, width: button, height: 58.0)
            return
        }

        let height = if (helpVisible) { 394.0 } else { 320.0 }
        card.layer.frame = box(x: x - 24.0, y: mid - height / 2.0, width: width, height: height)
        title.layer.frame = box(x: 20.0, y: 22.0, width: width - 40.0, height: 46.0)
        detail.layer.frame = if (helpVisible) {
            box(x: 16.0, y: 74.0, width: width - 32.0, height: height - 172.0)
        } else {
            box(x: 16.0, y: 86.0, width: width - 32.0, height: 52.0)
        }
        back.layer.frame = box(x: 24.0, y: height - 80.0, width: button, height: 52.0)
        resume.layer.frame = box(x: 24.0, y: 92.0, width: button, height: 52.0)
        again.layer.frame = box(x: 24.0, y: 162.0, width: button, height: 52.0)
        home.layer.frame = box(
            x: 24.0, y: if (back.hidden) { 232.0 } else { 162.0 },
            width: button, height: 52.0
        )
    }

    private let backdrop = TitleBackdrop()
    private let logo = GameLogo()
    private let card = UIView()
    private let title = label("", 27.0)
    private let detail = label("", 17.0)

    private var helpVisible = false

    private func showCard(text: String, helpVisible!: Bool = false) {
        this.helpVisible = helpVisible
        setNeedsLayout()
        hidden = false
        backgroundColor = Theme.dim
        card.hidden = false
        title.text = NSString(text)
        for (child in [backdrop.view, logo.view, play, help, resume, again, home, back]) {
            child.hidden = true
        }
    }
}

/**
 * A single baseline and the display font's own letter spacing keep the title compact.
 */
private class GameLogo {
    let view = UIView()

    init() {
        view.isAccessibilityElement = true
        view.accessibilityLabel = NSString("Tetris")
        shadow(view, opacity: 0.26)

        let parent = view
        let chars = [("T", Theme.peach), ("E", Theme.mint), ("T", Theme.lilac),
            ("R", Theme.peach), ("I", Theme.mint), ("S", Theme.lilac)]
        letters = Array(chars.size, { i =>
            let (char, color) = chars[i]
            let letter = label(char, 72.0, color: color)
            parent.addSubview(letter)
            letter
        })
    }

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
        view.layer.frame = box(x: x, y: midY - height / 2.0, width: width, height: height)
    }

    private let letters: Array<UILabel>
}

/**
 * Faint blocks at the outer edges of the title screen.
 */
private class TitleBackdrop {
    let view = UIView()

    init() {
        view.userInteractionEnabled = false
        view.accessibilityElementsHidden = true
        view.alpha = 0.29
        let parent = view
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
        tiles = Array(offsets.size, { index =>
            let group = index / TILES_PER_PIECE
            let tile = UIImageView(tileFor(groups[group][0]))
            parent.addSubview(tile)
            (tile, group, offsets[index])
        })
    }

    func layout(area: CGRect) {
        view.layer.frame = area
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

    private let tiles: Array<(UIImageView, Int64, Int64)>
}
