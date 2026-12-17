features {os.android}
package tetris

import tetris.game.*
import tetris.binding.*
import tetris.ui.*
import java.lang.*

private const ID_PAUSE = 1i32
private const NANOS_PER_MILLISECOND = 1_000_000
private const MILLIS_PER_SECOND = 1000.0

/**
 * Connects Android widgets, input and timer callbacks to the shared screen model.
 */
@Java
public class GameView <: FrameLayout & Runnable & View_OnClickListener {
    /**
     * Loads the gesture settings and native resources for this view.
     */
    public init(context: ?Context) {
        super(context)
        let ctx = context.getOrThrow()
        options = ctx.getSharedPreferences(JString("controls"), 0).getOrThrow()
        let full = options.getBoolean(JString("fullCellDrag"), false)
        let mode = options.getLong(JString("flickMode"), 0)
        model = GameViewModel(settings: GameSettings(fullCellDrag: full, mode: decodeFlickMode(mode)))
        ui = AndroidControls(ctx)
        painter = GamePainter(ui)
    }

    /**
     * Restores the current screen when Android attaches the view.
     */
    public override func onAttachedToWindow(): Unit {
        super.onAttachedToWindow()
        setBackgroundColor(color(PLUM))
        setWillNotDraw(false)
        refresh()
    }

    /**
     * Leave system navigation to Android only on the title screen.
     */
    public func handleBack(): Bool {
        let update = model.send(GoBack)
        if (let Unchanged <- update) { return false }
        render(update)
        true
    }

    /**
     * Advances the session at the scheduled gravity or clear deadline.
     */
    public override func run(): Unit { render(model.tick()) }

    /**
     * Pauses the game and cancels outstanding timer callbacks.
     */
    public override func onDetachedFromWindow(): Unit {
        render(model.send(PauseGame))
        super.onDetachedFromWindow()
    }

    /**
     * Pauses play when another window takes focus.
     */
    public override func onWindowFocusChanged(focused: Bool): Unit {
        super.onWindowFocusChanged(focused)
        if (!focused) { render(model.send(PauseGame)) }
    }

    /**
     * Recomputes the board and controls for the new viewport.
     */
    public override func onSizeChanged(w: Int32, h: Int32, oldW: Int32, oldH: Int32): Unit {
        super.onSizeChanged(w, h, oldW, oldH)
        painter.resize(w, h)
        model.cancelGesture()
        positionControls()
    }

    /**
     * Converts touch samples to density-independent gesture coordinates.
     */
    public override func onTouchEvent(event: ?MotionEvent): Bool {
        if (!pauseButtonVisible) { return false }
        let e = event ?? return false
        let phase = e.getActionMasked()
        let scale = Float64(ui.density)
        let x = Float64(e.getX()) / scale
        let y = Float64(e.getY()) / scale
        let time = Float64(e.getEventTime()) / MILLIS_PER_SECOND
        match {
            case phase == MotionEvent.ACTION_DOWN =>
                // Deliver drag samples without waiting for the next display batch.
                requestUnbufferedDispatch(e)
                model.beginGesture(x: x, y: y, time: time, cellSize: painter.layout.board.width / Float64(WIDTH),
                    midX: Float64(getWidth()) / (2.0 * scale))
            case phase == MotionEvent.ACTION_MOVE || phase == MotionEvent.ACTION_UP =>
                let state = if (phase == MotionEvent.ACTION_UP) { GestureState.End } else { GestureState.Move }
                render(model.updateGesture(state, x: x, y: y, time: time))
            case _ => model.cancelGesture()
        }
        return true
    }

    /**
     * Paints the current screen behind the native controls.
     */
    public override func onDraw(target: ?Canvas): Unit {
        painter.draw(target ?? return, state, model.screen)
    }

    /**
     * Dispatches a pause or menu button to the screen model.
     */
    public override func onClick(view: ?View): Unit {
        let id = (view ?? return).getId()
        if (id == ID_PAUSE) {
            render(model.send(PauseGame))
        } else if (let Some(action) <- menu.action(id)) {
            render(model.send(action))
        }
    }

    private let options: SharedPreferences
    private let ui: AndroidControls
    private let menu = AndroidMenu()
    private let painter: GamePainter
    private let model: GameViewModel
    private let state = ViewState()
    private var pauseButtonVisible = false

    private func cancelStep(): Unit {
        removeCallbacks(this)
    }

    private func startStep(delay: Duration): Unit {
        postDelayed(this, (delay.toNanoseconds() + NANOS_PER_MILLISECOND - 1) / NANOS_PER_MILLISECOND)
    }

    private func render(update: ViewUpdate) {
        let changes = state.apply(update, model, cancelStep, startStep)
        if (changes.settings) {
            let editor = options.edit().getOrThrow()
            editor.putBoolean(JString("fullCellDrag"), model.settings.fullCell)
            editor.putLong(JString("flickMode"), encodeFlickMode(model.settings.flickMode))
            editor.apply()
        }
        if (changes.menu || changes.settings) { refresh() }
        else if (changes.board) { invalidate() }
    }

    private func refresh() {
        if (let Playing <- model.screen) {
            if (!pauseButtonVisible) {
                pauseButtonVisible = true
                removeAllViews()
                let pause = ui.button("Ⅱ", color(PEACH), this, ID_PAUSE)
                pause.setTypeface(Typeface.DEFAULT_BOLD)
                pause.setContentDescription(caption(PAUSE_LABEL))
                addView(pause, ui.dp(Int32(PAUSE_SIZE)), ui.dp(Int32(PAUSE_SIZE)))
                positionControls()
            }
            invalidate()
            return
        }
        pauseButtonVisible = false
        removeAllViews()
        menu.show(this, ui, model)
        positionControls()
        invalidate()
    }

    private func positionControls() {
        let child = getChildAt(0) ?? return;
        if (pauseButtonVisible) {
            let pause = painter.layout.pause
            child.setX(Float32(pause.x) * ui.density)
            child.setY(Float32(pause.y) * ui.density)
        } else {
            let scale = Float64(ui.density)
            let inset = Int32(ScrollMenuLayout.inset(Float64(getWidth()) / scale) * scale + 0.5)
            let margin = ui.dp(ScrollMenuLayout.margin)
            child.setPadding(inset, margin, inset, margin)
        }
    }
}
