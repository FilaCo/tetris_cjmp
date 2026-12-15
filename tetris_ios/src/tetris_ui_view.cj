package tetris_ios

import objc.lang.*
import std.time.MonoTime
import tetris.{GameSession, GameAction, HEIGHT}
import tetris_ios.foundation.{NSTimer, NSNotificationCenter, NSNotification, NSString,
    UISceneActivationStateForegroundActive}
import tetris_ios.foundation.{UIView, CGRect, NSSet, UIEvent, UITouch}

/**
 * Displays a game session and handles single-finger game gestures.
 */
@ObjC
public class TetrisUIView <: UIView {
    /**
     * Creates a game view with a zero frame.
     */
    public init() {
        this(CGRect())
    }

    /**
     * Creates a game view in the supplied frame.
     */
    @ForeignName["initWithFrame:"]
    public init(frame: CGRect) {
        this(
            frame,
            GameSession(),
            boardBuf: Array(HEIGHT, repeat: 0),
            nextBuf: Array(HEIGHT, repeat: 0),
            highlighted: 0,
            gesture: None,
            timer: None,
            pausedByScene: true,
            activation: None,
            deactivation: None,
            lastWidth: 0.0,
            lastHeight: 0.0
        )
    }

    /**
     * Follow the scene hosting this view, including moves between windows.
     */
    public override func didMoveToWindow(): Unit {
        super.didMoveToWindow()
        pauseForScene()
        let center = NSNotificationCenter.defaultCenter
        if (let Some(token) <- activation) { center.removeObserver(token) }
        if (let Some(token) <- deactivation) { center.removeObserver(token) }
        activation = None
        deactivation = None

        let scene = window.flatMap { w => w.windowScene } ?? return;

        activation = center.addObserverForNameObjectQueueUsingBlock(
            NSString("UISceneDidActivateNotification"), scene, None,
            ObjCBlock({ _: NSNotification => resumeForScene() }))
        deactivation = center.addObserverForNameObjectQueueUsingBlock(
            NSString("UISceneWillDeactivateNotification"), scene, None,
            ObjCBlock({ _: NSNotification => pauseForScene() }))
        if (scene.activationState == UISceneActivationStateForegroundActive) { resumeForScene() }
    }

    /**
     * Starts tracking a single-finger gesture.
     */
    public override func touchesBeganWithEvent(touches: NSSet, event: ?UIEvent): Unit {
        gesture = None
        let touch = firstTouch(touches) ?? return
        let point = touch.locationInView(this)
        gesture = BoardGesture(x: point.x, y: point.y, startTime: touch.timestamp,
            cellSize: BoardLayout.fitting(bounds).cellSize, midX: bounds.origin.x + bounds.size.width / 2.0)
    }

    /**
     * Applies movement while the finger travels across the view.
     */
    public override func touchesMovedWithEvent(touches: NSSet, event: ?UIEvent): Unit {
        updateGesture(touches, Move)
    }

    /**
     * Applies the final gesture action and clears the touch state.
     */
    public override func touchesEndedWithEvent(touches: NSSet, event: ?UIEvent): Unit {
        updateGesture(touches, End)
        gesture = None
    }

    /**
     * Discards the cancelled gesture.
     */
    public override func touchesCancelledWithEvent(touches: NSSet, event: ?UIEvent): Unit {
        gesture = None
    }

    /**
     * Requests a redraw when the board changes size.
     */
    public override func layoutSubviews(): Unit {
        super.layoutSubviews()
        let area = bounds
        if (area.size.width != lastWidth || area.size.height != lastHeight) {
            gesture = None
            lastWidth = area.size.width
            lastHeight = area.size.height
            setNeedsDisplay()
        }
    }

    /**
     * Draws the board cells intersecting the invalidated rectangle.
     */
    public override func drawRect(rect: CGRect): Unit {
        drawBoard(BoardLayout.fitting(bounds), rect, boardBuf, highlighted)
    }

    private TetrisUIView(
        frame: CGRect,
        private let session: GameSession,
        private let boardBuf!: Array<UInt32>,
        private let nextBuf!: Array<UInt32>,
        private var highlighted!: UInt32,

        private var gesture!: ?BoardGesture,
        private var timer!: ?NSTimer,
        private var pausedByScene!: Bool,
        private var activation!: ?ObjCId,
        private var deactivation!: ?ObjCId,
        private var lastWidth!: Float64,
        private var lastHeight!: Float64
    ) {
        super(frame)

        session.newGame()
        session.apply(Pause)
        session.snapshot(boardBuf)
    }

    private func resumeForScene() {
        if (!pausedByScene) { return }
        pausedByScene = false
        session.apply(Resume)
        scheduleStep()
    }

    private func pauseForScene() {
        gesture = None
        if (session.nextStep.isNone()) { return }
        session.apply(Pause, at: MonoTime.now())
        pausedByScene = true
        scheduleStep()
        refreshBoard()
    }

    private func scheduleStep(): Unit {
        timer?.invalidate()
        timer = None
        if (let Some(remaining) <- session.nextStep) {
            let seconds = Float64(remaining.toNanoseconds()) / 1.0e9
            timer = NSTimer.scheduledTimerWithTimeIntervalRepeatsBlock(seconds, false,
                ObjCBlock({ _: NSTimer =>
                    if (session.tick(MonoTime.now())) { refreshBoard() }
                    scheduleStep()
                }))
        }
    }

    private func firstTouch(touches: NSSet) {
        touches.anyObject().flatMap { obj => obj as UITouch }
    }

    private func updateGesture(touches: NSSet, state: GestureState) {
        let active = gesture ?? return
        let touch = firstTouch(touches) ?? return
        let point = touch.locationInView(this)
        session.tick(MonoTime.now())
        active.update(state, x: point.x, y: point.y, time: touch.timestamp) { action =>
            session.apply(action)
        }
        scheduleStep()
        refreshBoard()
    }

    private func refreshBoard() {
        let layout = BoardLayout.fitting(bounds)
        session.snapshot(nextBuf)
        let nextHighlight = session.clearingRows

        invalidateChanges(before: boardBuf, after: nextBuf,
            previousHighlight: highlighted, nextHighlight: nextHighlight) { col, row, width =>
            setNeedsDisplayInRect(layout.rect(col: col, row: row, width: width, height: 1))
        }

        nextBuf.copyTo(boardBuf, 0, 0, HEIGHT)
        highlighted = nextHighlight
    }
}
