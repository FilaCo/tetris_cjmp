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
public class TetrisView <: FrameLayout & Runnable & View_OnClickListener {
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
        menuLayer = FrameLayout(ctx)
        let pause = ui.button("Ⅱ", color(PEACH), None, ID_PAUSE)
        pause.setTypeface(Typeface.DEFAULT_BOLD)
        pause.setContentDescription(caption(PAUSE_LABEL))
        display = GameDisplay(AndroidViewContext(painter, state, pause, ui))
        hud = display.hud
        pause.setOnClickListener(this)
        addView(hud.root, -1, -1)
        addView(menuLayer, -1, -1)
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
        hud.resize(w, h)
        let scale = Float64(ui.density)
        title = TitleLayout(Float64(w) / scale, Float64(h) / scale)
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
                model.beginGesture(x: x, y: y, time: time, cellSize: hud.layout.board.width / Float64(WIDTH),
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
        if (let Title <- model.screen) { painter.drawTitle(target ?? return, title) }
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
    private let menu = GameMenu()
    private let hud: HudView
    private let display: GameDisplay
    private let menuLayer: FrameLayout
    private var title = TitleLayout(0.0, 0.0)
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
        display.render(changes, state)
        if (changes.menu || changes.settings) { refresh() }
    }

    private func refresh() {
        menuLayer.removeAllViews()
        if (let Some(content) <- menuContent(model.screen, model.settings, model.game.score)) {
            pauseButtonVisible = false
            hud.root.setVisibility(if (content.overlay) { View.VISIBLE } else { View.GONE })
            hud.root.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_NO_HIDE_DESCENDANTS)
            hud.pause.setVisibility(View.INVISIBLE)
            menuLayer.setVisibility(View.VISIBLE)
            menu.show(menuLayer, ui, this, content)
            positionControls()
        } else {
            pauseButtonVisible = true
            menuLayer.setVisibility(View.GONE)
            hud.root.setVisibility(View.VISIBLE)
            hud.root.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_AUTO)
            hud.pause.setVisibility(View.VISIBLE)
        }
        invalidate()
    }

    private func positionControls() {
        let scale = Float64(ui.density)
        let inset = Int32(ScrollMenuLayout.inset(Float64(getWidth()) / scale) * scale + 0.5)
        let margin = ui.dp(ScrollMenuLayout.margin)
        menuLayer.getChildAt(0)?.setPadding(inset, margin, inset, margin)
    }
}
