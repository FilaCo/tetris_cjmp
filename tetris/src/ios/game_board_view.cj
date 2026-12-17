features {user.tetris.apple, os.ios}
package tetris

import tetris.game.*
import tetris.ui.*
import objc.lang.*
import std.time.MonoTime
import tetris.foundation.{NSTimer, NSNotificationCenter, NSNotification, NSString,
    UISceneActivationStateForegroundActive}
import tetris.foundation.{UIView, CGRect}

/**
 * Displays a game session and applies gestures from the play screen.
 */
@ObjC
class GameBoardView <: UIView {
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
            skyline: 0,
            timer: None,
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
        pause()
        let center = NSNotificationCenter.defaultCenter
        if (let Some(token) <- deactivation) { center.removeObserver(token) }
        deactivation = None
        observerKeepAlive = None

        let scene = window.flatMap { w => w.windowScene } ?? return;
        let block = ObjCBlock({ _: NSNotification => pause() })
        observerKeepAlive = block
        deactivation = center.addObserverForNameObjectQueueUsingBlock(
            NSString("UISceneWillDeactivateNotification"), scene, None, block)
    }

    /**
     * Requests a redraw when the board changes size.
     */
    public override func layoutSubviews(): Unit {
        super.layoutSubviews()
        let area = bounds
        if (area.size.width != lastWidth || area.size.height != lastHeight) {
            lastWidth = area.size.width
            lastHeight = area.size.height
            setNeedsDisplay()
        }
    }

    /**
     * Draws the board cells intersecting the invalidated rectangle.
     */
    public override func drawRect(rect: CGRect): Unit {
        paintBoard(boardLayout(bounds), rect, boardBuf, highlighted, skyline)
    }

    var changed: ?(GameSession) -> Unit = None

    func start() {
        session.newGame()
        refreshSession()
    }

    func resume() {
        let scene = window.flatMap { w => w.windowScene } ?? return;
        if (scene.activationState != UISceneActivationStateForegroundActive) { return }
        session.apply(Resume)
        refreshSession()
    }

    func pause() {
        if (session.nextStep.isNone()) { return }
        session.apply(Pause, at: MonoTime.now())
        refreshSession()
    }

    func updateGesture(active: BoardGesture, state: GestureState, x!: Float64, y!: Float64, time!: Float64) {
        if (session.nextStep.isNone()) { return }
        let stepped = session.tick(MonoTime.now())
        let effect = active.update(state, x: x, y: y, time: time) { action => session.apply(action) }

        // A pending gravity timer already has the right deadline for moves and turns.
        if (!stepped) {
            match (effect) {
                case NoAction => return
                case MoveOrTurn =>
                    refreshBoard()
                    return
                case Drop => ()
            }
        }
        refreshSession()
    }

    /**
     * Keep Cangjie wrappers alive while UIKit holds their copies (docs/sdk-issues.md).
     */
    private var observerKeepAlive: ?ObjCBlock<(NSNotification) -> Unit> = None
    private var timerKeepAlive: ?ObjCBlock<(NSTimer) -> Unit> = None

    private GameBoardView(
        frame: CGRect,
        private let session: GameSession,
        private var boardBuf!: Array<UInt32>,
        private var nextBuf!: Array<UInt32>,
        private var highlighted!: UInt32,
        private var skyline!: UInt32,

        private var timer!: ?NSTimer,
        private var deactivation!: ?ObjCId,
        private var lastWidth!: Float64,
        private var lastHeight!: Float64
    ) {
        super(frame)

        backgroundColor = Theme.field
    }

    private func refreshSession() {
        scheduleStep()
        refreshBoard()
        if (let Some(update) <- changed) { update(session) }
    }

    private func scheduleStep(): Unit {
        timer?.invalidate()
        timer = None
        timerKeepAlive = None
        if (let Some(remaining) <- session.nextStep) {
            let seconds = Float64(remaining.toNanoseconds()) / 1.0e9
            let block = ObjCBlock({ _: NSTimer =>
                if (session.tick(MonoTime.now())) {
                    refreshSession()
                } else {
                    scheduleStep()
                }
            })
            timerKeepAlive = block
            timer = NSTimer.scheduledTimerWithTimeIntervalRepeatsBlock(seconds, false, block)
        }
    }

    private func refreshBoard() {
        let layout = boardLayout(bounds)
        session.snapshot(nextBuf)
        let nextHighlight = session.clearingRows

        let nextSkyline = session.skyline
        if (skyline != nextSkyline) {
            skyline = nextSkyline
            setNeedsDisplayInRect(cgRect(layout.rect(col: 0, row: SKYLINE_OFFSET, width: WIDTH, height: 1)))
        }

        invalidateChanges(before: boardBuf, after: nextBuf,
            previousHighlight: highlighted, nextHighlight: nextHighlight) { col, row, width =>
            setNeedsDisplayInRect(cgRect(layout.rect(col: col, row: row, width: width, height: 1)))
        }

        let previous = boardBuf
        boardBuf = nextBuf
        nextBuf = previous
        highlighted = nextHighlight
    }
}
