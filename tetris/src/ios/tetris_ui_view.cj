features {user.tetris.apple, os.ios}
package tetris

import tetris.game.*
import tetris.ui.*
import objc.lang.*
import tetris.foundation.*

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
        this(frame, NSUserDefaults.standardUserDefaults)
    }

    /**
     * Keep callbacks scoped to this window's lifetime.
     */
    public override func didMoveToWindow(): Unit {
        super.didMoveToWindow()
        if (window.isNone()) {
            gesture = None
            hud.board.pause()
            hud.board.changed = None
            for (control in [hud.pause, menu.play, menu.help, menu.back, menu.resume, menu.again, menu.home,
                menu.settings, menu.pauseSettings, menu.drag, menu.hardDropSwipe]) {
                control.unbind()
            }
            return
        }
        hud.board.changed = { game: GameSession => update(game) }
        hud.pause.bind { => hud.board.pause() }
        menu.play.bind { => navigate(screen.restart()) }
        menu.help.bind { => navigate(Help) }
        menu.settings.bind { => navigate(Settings) }
        menu.pauseSettings.bind { => navigate(PauseSettings) }
        menu.drag.bind { =>
            settings.toggleDrag()
            defaults.setBoolForKey(settings.fullCell, dragKey)
            menu.updateSettings(settings)
        }
        menu.hardDropSwipe.bind { =>
            settings.cycleFlick()
            defaults.setIntegerForKey(encodeFlickMode(settings.flickMode), flickKey)
            menu.updateSettings(settings)
        }
        menu.back.bind { => navigate(screen.cancel()) }
        menu.resume.bind { => hud.board.resume() }
        menu.again.bind { => navigate(screen.restart()) }
        menu.home.bind { => navigate(screen.home()) }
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
                gesture = None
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
        if (let Playing <- screen && !target.isDescendantOfView(hud.pause)) {
            return this
        }
        target
    }

    /**
     * The starting half of the screen determines tap rotation.
     */
    public override func touchesBeganWithEvent(touches: NSSet, event: ?UIEvent): Unit {
        if (let Playing <- screen) {
            let touch = firstTouch(touches) ?? return
            let point = touch.locationInView(this)
            gesture = BoardGesture(x: point.x, y: point.y, startTime: touch.timestamp,
                cellSize: boardLayout(hud.board.bounds).cellSize, midX: bounds.size.width / 2.0,
                fullCell: settings.fullCell, flickMillis: settings.flickMode.millis)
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
        gesture = None
    }

    private static let dragKey = NSString("fullCellDrag")
    private static let flickKey = NSString("flickMode")

    private init(frame: CGRect, defaults: NSUserDefaults) {
        this(frame, defaults, GameSettings(
            fullCellDrag: defaults.boolForKey(dragKey),
            mode: decodeFlickMode(defaults.integerForKey(flickKey))
        ), hud: GameHUD(), menu: GameMenu(), screen: MenuState.Title, gesture: None)
    }

    private TetrisUIView(
        frame: CGRect,
        private let defaults: NSUserDefaults,
        private let settings: GameSettings,
        private let hud!: GameHUD,
        private let menu!: GameMenu,
        private var screen!: MenuState,
        private var gesture!: ?BoardGesture
    ) {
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
        let active = gesture ?? return
        let touch = firstTouch(touches) ?? return
        let point = touch.locationInView(this)
        hud.board.updateGesture(active, state, x: point.x, y: point.y, time: touch.timestamp)
        if (let End <- state) { gesture = None }
    }

    private func navigate(destination: MenuState) {
        match (destination) {
            case Playing => hud.board.start()
            case _ => show(destination)
        }
    }

    private func update(game: GameSession) {
        hud.update(game)
        match (game.state) {
            case Running(_) =>
                if (let Playing <- screen) { return }
                show(Playing)
            case Paused(_) => show(PauseMenu)
            case GameOver => show(Result, score: game.score)
            case Idle => show(Title)
        }
    }

    private func show(destination: MenuState, score!: Int64 = 0) {
        gesture = None
        screen = destination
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
            case Result => menu.showResult(score)
            case ConfirmRestart => menu.showConfirmation(restart: true)
            case ConfirmExit => menu.showConfirmation(restart: false)
        }
        menu.alpha = 0.0
        UIView.animateWithDurationAnimations(0.16, ObjCBlock({ => menu.alpha = 1.0 }))
    }
}
