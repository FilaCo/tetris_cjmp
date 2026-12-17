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
        send(PauseGame)
        hud.pause.unbind()
        menu.unbind()
        let center = NSNotificationCenter.defaultCenter
        if (let Some(token) <- deactivation) { center.removeObserver(token) }
        deactivation = None
        observerKeepAlive = None

        if (window.isNone()) { return }
        hud.pause.bind { => send(PauseGame) }
        showMenu()
        let scene = window.flatMap { w => w.windowScene } ?? return;
        let block = ObjCBlock({ _: NSNotification => send(PauseGame) })
        observerKeepAlive = block
        deactivation = center.addObserverForNameObjectQueueUsingBlock(
            NSString("UISceneWillDeactivateNotification"), scene, None, block)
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

    private let model = GameViewModel(settings: loadControls())
    private var timer: ?NSTimer = None
    private var deactivation: ?ObjCId = None

    /**
     * Keep Cangjie wrappers alive while UIKit holds their copies (docs/sdk-issues.md).
     */
    private var observerKeepAlive: ?ObjCBlock<(NSNotification) -> Unit> = None
    private var timerKeepAlive: ?ObjCBlock<(NSTimer) -> Unit> = None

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
        render(model.updateGesture(state, x: point.x, y: point.y, time: touch.timestamp))
    }

    private func send(action: MenuAction): Unit {
        if (let ResumeGame <- action) {
            let scene = window.flatMap { w => w.windowScene } ?? return;
            if (scene.activationState != UISceneActivationStateForegroundActive) { return }
        }
        render(model.send(action))
    }

    private func scheduleStep(): Unit {
        timer?.invalidate()
        timer = None
        timerKeepAlive = None
        if (let Some(remaining) <- model.game.nextStep) {
            let seconds = Float64(remaining.toNanoseconds()) / 1.0e9
            let block = ObjCBlock({ _: NSTimer => render(model.tick()) })
            timerKeepAlive = block
            timer = NSTimer.scheduledTimerWithTimeIntervalRepeatsBlock(seconds, false, block)
        }
    }

    private func render(update: ViewUpdate): Unit {
        match (update) {
            case Unchanged => return
            case BoardOnly =>
                hud.board.refreshBoard(model.game)
                return
            case TimerOnly =>
                scheduleStep()
                return
            case SettingsChanged =>
                let settings = model.settings
                let defaults = NSUserDefaults.standardUserDefaults
                defaults.setBoolForKey(settings.fullCell, dragKey)
                defaults.setIntegerForKey(encodeFlickMode(settings.flickMode), flickKey)
                if (let Some(content) <- menuContent(model.screen, settings, model.game.score)) {
                    menu.updateLabels(content)
                }
                return
            case SessionChanged =>
                scheduleStep()
                hud.board.refreshBoard(model.game)
                hud.update(model.game)
                if (let Playing <- model.screen && menu.hidden) { return }
            case MenuChanged => ()
        }
        showMenu()
    }

    private func showMenu(): Unit {
        setNeedsLayout()
        if (let Some(content) <- menuContent(model.screen, model.settings, model.game.score)) {
            hud.hidden = !content.overlay
            menu.show(content) { action => send(action) }
            menu.alpha = 0.0
            UIView.animateWithDurationAnimations(0.16, ObjCBlock({ => menu.alpha = 1.0 }))
        } else {
            hud.hidden = false
            menu.hidden = true
            menu.unbind()
        }
    }
}
