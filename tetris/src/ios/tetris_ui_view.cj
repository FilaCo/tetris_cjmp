features {user.tetris.apple, os.ios}
package tetris

import tetris.ui.*
import objc.lang.*
import tetris.foundation.*

private let dragKey = NSString("fullCellDrag")
private let flickKey = NSString("flickMode")

func loadControls() {
    let defaults = NSUserDefaults.standardUserDefaults
    GameSettings(fullCellDrag: defaults.boolForKey(dragKey),
        mode: decodeFlickMode(defaults.integerForKey(flickKey)))
}

/**
 * Self-contained iOS game screen, including navigation and the playfield.
 */
@ObjC
public class TetrisUIView <: UIView {
    /**
     * Creates the screen in the main menu.
     */
    public init() { this(CGRect()) }

    /**
     * Creates the screen with a supplied frame.
     */
    @ForeignName["initWithFrame:"]
    public init(frame: CGRect) {
        this(frame, hud: GameHUD(), menu: GameMenu())
    }

    /**
     * Keep callbacks scoped to this window's lifetime.
     */
    public override func didMoveToWindow(): Unit {
        super.didMoveToWindow()
        if (window.isNone()) {
            hud.board.send(PauseGame)
            hud.board.changed = None
            for (control in [hud.pause, menu.play, menu.help, menu.back, menu.resume, menu.again, menu.home,
                menu.settings, menu.pauseSettings, menu.drag, menu.hardDropSwipe]) {
                control.unbind()
            }
            return
        }
        hud.board.changed = { update: ViewUpdate => render(update) }
        hud.pause.bind { => hud.board.send(PauseGame) }
        menu.play.bind { => hud.board.send(PlayGame) }
        menu.help.bind { => hud.board.send(OpenHelp) }
        menu.settings.bind { => hud.board.send(OpenSettings) }
        menu.pauseSettings.bind { => hud.board.send(OpenSettings) }
        menu.drag.bind { => hud.board.send(ToggleDrag) }
        menu.hardDropSwipe.bind { => hud.board.send(CycleFlick) }
        menu.back.bind { => hud.board.send(GoBack) }
        menu.resume.bind { => hud.board.send(ResumeGame) }
        menu.again.bind { => hud.board.send(PlayGame) }
        menu.home.bind { => hud.board.send(LeaveGame) }
    }

    /**
     * Fit both layers inside the host's available safe area.
     */
    public override func layoutSubviews(): Unit {
        super.layoutSubviews()
        if (!hud.hidden) {
            let previous = hud.bounds.size
            hud.layer.frame = safeArea(this)
            if (previous.width != hud.bounds.size.width || previous.height != hud.bounds.size.height) {
                model.cancelGesture()
            }
        }
        if (!menu.hidden) {
            menu.layer.frame = bounds
        }
    }

    /**
     * Route the entire play screen through one single-touch responder, except Pause.
     */
    public override func hitTestWithEvent(point: CGPoint, event: ?UIEvent): ?UIView {
        let target = super.hitTestWithEvent(point, event) ?? return None
        if (let Playing <- model.screen && !target.isDescendantOfView(hud.pause)) {
            return this
        }
        target
    }

    /**
     * The starting half of the screen determines tap rotation.
     */
    public override func touchesBeganWithEvent(touches: NSSet, event: ?UIEvent): Unit {
        if (let Playing <- model.screen) {
            let touch = firstTouch(touches) ?? return
            let point = touch.locationInView(this)
            model.beginGesture(x: point.x, y: point.y, time: touch.timestamp,
                cellSize: boardLayout(hud.board.bounds).cellSize, midX: bounds.size.width / 2.0)
        }
    }

    /**
     * Keep the same coordinate system across the entire screen.
     */
    public override func touchesMovedWithEvent(touches: NSSet, event: ?UIEvent): Unit {
        updateGesture(touches, Move)
    }

    /**
     * Release completes a tap or downward swipe.
     */
    public override func touchesEndedWithEvent(touches: NSSet, event: ?UIEvent): Unit {
        updateGesture(touches, End)
    }

    /**
     * Cancel without performing a drop.
     */
    public override func touchesCancelledWithEvent(touches: NSSet, event: ?UIEvent): Unit {
        model.cancelGesture()
    }

    private prop model: GameViewModel { get() { hud.board.model } }

    private TetrisUIView(frame: CGRect, private let hud!: GameHUD, private let menu!: GameMenu) {
        super(frame)
        backgroundColor = Theme.plum
        addSubview(hud)
        addSubview(menu)
        hud.hidden = true
    }

    private func firstTouch(touches: NSSet) {
        touches.anyObject().flatMap { obj => obj as UITouch }
    }

    private func updateGesture(touches: NSSet, state: GestureState) {
        let touch = firstTouch(touches) ?? return
        let point = touch.locationInView(this)
        hud.board.render(model.updateGesture(state, x: point.x, y: point.y, time: touch.timestamp))
    }

    private func render(update: ViewUpdate) {
        let settings = model.settings
        if (let SettingsChanged <- update) {
            let defaults = NSUserDefaults.standardUserDefaults
            defaults.setBoolForKey(settings.fullCell, dragKey)
            defaults.setIntegerForKey(encodeFlickMode(settings.flickMode), flickKey)
            menu.updateSettings(settings)
            return
        }
        if (let SessionChanged <- update) {
            hud.update(model.game)
            if (let Playing <- model.screen && menu.hidden) { return }
        }

        let destination = model.screen
        setNeedsLayout()
        hud.hidden = match (destination) {
            case Title | Help | Settings => true
            case _ => false
        }
        match (destination) {
            case Playing =>
                menu.hidden = true
                return
            case Title => menu.showTitle()
            case Help => menu.showHelp(settings)
            case Settings | PauseSettings => menu.showSettings(settings)
            case PauseMenu => menu.showPause()
            case Result => menu.showResult(model.game.score)
            case ConfirmRestart => menu.showConfirmation(restart: true)
            case ConfirmExit => menu.showConfirmation(restart: false)
        }
        menu.alpha = 0.0
        UIView.animateWithDurationAnimations(0.16, ObjCBlock({ => menu.alpha = 1.0 }))
    }
}
