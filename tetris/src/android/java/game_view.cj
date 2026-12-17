features {user.tetris.android, os.android}
package tetris

import tetris.game.*
import tetris.ui.*
import java.lang.*

private const ID_PLAY = 1i32
private const ID_HELP = 2i32
private const ID_SETTINGS = 3i32
private const ID_BACK = 4i32
private const ID_DRAG = 5i32
private const ID_SWIPE = 6i32
private const ID_RESUME = 7i32
private const ID_LEAVE = 8i32
private const ID_PAUSE = 9i32

private const NANOS_PER_MILLISECOND = 1_000_000

/**
 * Connects Android widgets, input and timer callbacks to the shared screen model.
 */
@Java
public class GameView <: FrameLayout & Runnable & View_OnClickListener {
    private let options: SharedPreferences
    private let ui: AndroidControls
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
        setBackgroundColor(PLUM)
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
                model.beginGesture(x: x, y: y, time: time, cellSize: Float64(painter.fieldWidth) / (Float64(WIDTH) * scale),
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
                let pause = ui.button("Ⅱ", PEACH, this, ID_PAUSE)
                pause.setTypeface(Typeface.DEFAULT_BOLD)
                pause.setContentDescription(caption("Pause"))
                addView(pause, ui.dp(48), ui.dp(48))
                positionControls()
            }
            invalidate()
            return
        }
        pauseButtonVisible = false
        removeAllViews()
        showMenu()
        positionControls()
        invalidate()
    }

    private func positionControls() {
        let child = getChildAt(0) ?? return;
        if (pauseButtonVisible) {
            let span = max(painter.fieldWidth, min(ui.dp(320), getWidth() - ui.dp(32)))
            child.setX(Float32(getWidth() + span) / 2.0 - Float32(ui.dp(48)))
            child.setY(Float32(painter.top - ui.dp(62)))
        } else {
            let inset = max(ui.dp(16), (getWidth() - ui.dp(344)) / 2)
            child.setPadding(inset, ui.dp(16), inset, ui.dp(16))
        }
    }

    public override func onClick(view: ?View): Unit {
        let id = (view ?? return).getId()
        let action: MenuAction = match {
            case id == ID_PLAY => PlayGame
            case id == ID_HELP => OpenHelp
            case id == ID_SETTINGS => OpenSettings
            case id == ID_BACK => GoBack
            case id == ID_DRAG => ToggleDrag
            case id == ID_SWIPE => CycleFlick
            case id == ID_RESUME => ResumeGame
            case id == ID_LEAVE => LeaveGame
            case id == ID_PAUSE => PauseGame
            case _ => return
        }
        render(model.send(action))
    }

    private func showMenu() {
        let screen = model.screen
        let settings = model.settings
        match (screen) {
            case Title =>
                let card = ui.menu(this, "", false)
                ui.logo(card)
                ui.control(card, "PLAY", MINT, this, ID_PLAY)
                ui.control(card, "HOW TO PLAY", LILAC, this, ID_HELP)
                ui.control(card, "SETTINGS", PEACH, this, ID_SETTINGS)
            case Help =>
                let card = ui.menu(this, "HOW TO PLAY", false)
                let hint = if (settings.flickMode.millis > 0) { "\n\nSwipe down for an instant drop." } else { "" }
                ui.label(card, "Tap the left or right half of the screen to rotate in that direction.\n\n" +
                    "Drag sideways to move.\nDrag down to lower the piece." + hint, 17)
                ui.control(card, "GOT IT", MINT, this, ID_BACK)
            case Settings | PauseSettings =>
                let overlay = if (let PauseSettings <- screen) { true } else { false }
                let card = ui.menu(this, "SETTINGS", overlay)
                let drag = if (settings.fullCell) { "FULL CELL" } else { "HALF CELL" }
                let millis = settings.flickMode.millis
                let swipe = if (millis == 0) { "OFF" } else { "${millis} MS" }
                ui.control(card, "DRAG  " + drag, PEACH, this, ID_DRAG)
                ui.control(card, "HARD DROP SWIPE  " + swipe, LILAC, this, ID_SWIPE)
                ui.control(card, "BACK", MINT, this, ID_BACK)
            case PauseMenu =>
                let card = ui.menu(this, "PAUSED", true)
                ui.control(card, "RESUME", MINT, this, ID_RESUME)
                ui.control(card, "RESTART", PEACH, this, ID_PLAY)
                ui.control(card, "SETTINGS", LILAC, this, ID_SETTINGS)
                ui.control(card, "MAIN MENU", LILAC, this, ID_LEAVE)
            case Result =>
                let card = ui.menu(this, "GAME OVER", true)
                ui.label(card, "SCORE ${model.game.score}", 22)
                ui.control(card, "PLAY AGAIN", PEACH, this, ID_PLAY)
                ui.control(card, "MAIN MENU", LILAC, this, ID_LEAVE)
            case ConfirmRestart | ConfirmExit =>
                let restart = if (let ConfirmRestart <- screen) { true } else { false }
                let card = ui.menu(this, if (restart) { "RESTART?" } else { "QUIT GAME?" }, true)
                ui.label(card, "Your current game will be lost.", 17)
                if (restart) {
                    ui.control(card, "RESTART", PEACH, this, ID_PLAY)
                } else {
                    ui.control(card, "QUIT", PEACH, this, ID_LEAVE)
                }
                ui.control(card, "CANCEL", MINT, this, ID_BACK)
            case Playing => ()
        }
    }
}

const func tileIndex(kind: CellKind) {
    match (kind) {
        case I => 0
        case O => 1
        case T => 2
        case S => 3
        case Z => 4
        case J => 5
        case L => 6
        case Empty => -1
    }
}
