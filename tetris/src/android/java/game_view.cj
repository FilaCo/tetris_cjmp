features {user.tetris.android, os.android}
package tetris

import tetris.game.*
import tetris.ui.*
import java.lang.*

private const ID_PAUSE = 1i32
private const NANOS_PER_MILLISECOND = 1_000_000

/**
 * Connects Android widgets, input and timer callbacks to the shared screen model.
 */
@Java
public class GameView <: FrameLayout & Runnable & View_OnClickListener {
    private let options: SharedPreferences
    private let ui: AndroidControls
    private let menu = AndroidMenu()
    private let painter: GamePainter
    private let model: GameViewModel
    private var pauseButtonVisible = false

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

    public override func run(): Unit { render(model.tick()) }

    private func render(update: ViewUpdate) {
        match (update) {
            case Unchanged => ()
            case BoardOnly => invalidate()
            case TimerOnly => scheduleStep()
            case SessionChanged | MenuChanged => refresh()
            case SettingsChanged =>
                let editor = options.edit().getOrThrow()
                editor.putBoolean(JString("fullCellDrag"), model.settings.fullCell)
                editor.putLong(JString("flickMode"), encodeFlickMode(model.settings.flickMode))
                editor.apply()
                refresh()
        }
    }

    public override func onDetachedFromWindow(): Unit {
        render(model.send(PauseGame))
        removeCallbacks(this)
        super.onDetachedFromWindow()
    }

    public override func onWindowFocusChanged(focused: Bool): Unit {
        super.onWindowFocusChanged(focused)
        if (!focused) { render(model.send(PauseGame)) }
    }

    public override func onSizeChanged(w: Int32, h: Int32, oldW: Int32, oldH: Int32): Unit {
        super.onSizeChanged(w, h, oldW, oldH)
        painter.resize(w, h)
        model.cancelGesture()
        positionControls()
    }

    public override func onTouchEvent(event: ?MotionEvent): Bool {
        if (!pauseButtonVisible) { return false }
        let e = event ?? return false
        let phase = e.getActionMasked()
        let scale = Float64(ui.density)
        let x = Float64(e.getX()) / scale
        let y = Float64(e.getY()) / scale
        let time = Float64(e.getEventTime()) / 1000.0
        match {
            case phase == MotionEvent.ACTION_DOWN =>
                model.beginGesture(x: x, y: y, time: time, cellSize: painter.layout.board.width / Float64(WIDTH),
                    midX: Float64(getWidth()) / (2.0 * scale))
            case phase == MotionEvent.ACTION_MOVE || phase == MotionEvent.ACTION_UP =>
                let state = if (phase == MotionEvent.ACTION_UP) { GestureState.End } else { GestureState.Move }
                render(model.updateGesture(state, x: x, y: y, time: time))
            case _ => model.cancelGesture()
        }
        return true
    }

    public override func onDraw(target: ?Canvas): Unit {
        painter.draw(target ?? return, model.game, model.screen)
    }

    private func scheduleStep() {
        removeCallbacks(this)
        if (let Some(delay) <- model.game.nextStep) {
            postDelayed(this, (delay.toNanoseconds() + NANOS_PER_MILLISECOND - 1) / NANOS_PER_MILLISECOND)
        }
    }

    private func refresh() {
        scheduleStep()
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
            let inset = max(ui.dp(16), (getWidth() - ui.dp(344)) / 2)
            child.setPadding(inset, ui.dp(16), inset, ui.dp(16))
        }
    }

    public override func onClick(view: ?View): Unit {
        let id = (view ?? return).getId()
        if (id == ID_PAUSE) {
            render(model.send(PauseGame))
        } else if (let Some(action) <- menu.action(id)) {
            render(model.send(action))
        }
    }
}
