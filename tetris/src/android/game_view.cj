features {os.android}
package tetris

import tetris.game.*
import tetris.ui.*
import std.time.MonoTime

/**
 * Host tests also select os.android, but only the Android target has Java interop.
 */
@When[os == "Linux"]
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
 * Owns navigation, gestures and the session. Uses Android widgets and Canvas directly.
 */
@When[os == "Linux"]
@Java
public class GameView <: FrameLayout & Runnable & View_OnClickListener {
    private let options: SharedPreferences
    private let ui: AndroidControls
    private let painter: GamePainter
    private var playing = false

    public init(context: ?Context) {
        super(context)
        let ctx = context.getOrThrow()
        options = ctx.getSharedPreferences(JString("controls"), 0).getOrThrow()
        ui = AndroidControls(ctx)
        painter = GamePainter(ui)
    }

    public override func onAttachedToWindow(): Unit {
        super.onAttachedToWindow()
        setBackgroundColor(PLUM)
        setWillNotDraw(false)
        let full = options.getBoolean(JString("fullCellDrag"), false)
        let mode = options.getLong(JString("flickMode"), 0)
        settings = GameSettings(fullCellDrag: full, mode: decodeFlickMode(mode))
        refresh()
    }

    /** Leave system navigation to Android only on the title screen. */
    public func handleBack(): Bool {
        match (screen) {
            case Title => return false
            case Playing => pauseGame()
            case PauseMenu => resumeGame()
            case Result => leave()
            case Help | Settings | PauseSettings | ConfirmRestart | ConfirmExit => cancelMenu()
        }
        return true
    }

    /**
     * Starts a game or requests restart confirmation.
     */
    private func play(): Unit {
        screen = screen.restart()
        if (let Playing <- screen) { game.newGame() }
        refresh()
    }

    /**
     * Requests confirmation before leaving a paused game.
     */
    private func leave(): Unit {
        screen = screen.home()
        refresh()
    }

    /**
     * Returns to the preceding menu.
     */
    private func cancelMenu(): Unit {
        screen = screen.cancel()
        refresh()
    }

    /**
     * Shows controls for the selected gesture settings.
     */
    private func help(): Unit {
        screen = Help
        refresh()
    }

    /**
     * Opens settings from the title or pause menu.
     */
    private func preferences(): Unit {
        screen = if (let PauseMenu <- screen) { PauseSettings } else { Settings }
        refresh()
    }

    /**
     * Updates and saves one control preference.
     */
    private func changeSetting(drag: Bool): Unit {
        if (drag) { settings.toggleDrag() } else { settings.cycleFlick() }
        let editor = options.edit().getOrThrow()
        editor.putBoolean(JString("fullCellDrag"), settings.fullCell)
        editor.putLong(JString("flickMode"), encodeFlickMode(settings.flickMode))
        editor.apply()
        refresh()
    }

    /**
     * Freezes the game clock before displaying the pause menu.
     */
    private func pauseGame(): Unit {
        if (let Playing <- screen) {
            game.apply(Pause, at: MonoTime.now())
            screen = PauseMenu
            refresh()
        }
    }

    /**
     * Continues with the time remaining at pause.
     */
    private func resumeGame(): Unit {
        game.apply(Resume)
        screen = Playing
        refresh()
    }

    /**
     * Advances the session on a one-shot timer callback.
     */
    public override func run(): Unit {
        if (let Playing <- screen) {
            game.tick(MonoTime.now())
            refresh()
        }
    }

    /**
     * Processes one MotionEvent sample in dp and seconds.
     */
    private func touch(phase: Int32, x: Float64, y: Float64, time: Float64,
        cell: Float64, mid: Float64): Unit {
        if (let Playing <- screen) {
            if (phase == MotionEvent.ACTION_DOWN) {
                gesture = BoardGesture(x: x, y: y, startTime: time, cellSize: cell, midX: mid,
                    fullCell: settings.fullCell, flickMillis: settings.flickMode.millis)
                return
            }
            let active = gesture ?? return;
            if (phase != MotionEvent.ACTION_MOVE) { gesture = None }
            if (phase != MotionEvent.ACTION_UP && phase != MotionEvent.ACTION_MOVE) { return }
            let stepped = game.tick(MonoTime.now())
            let effect = active.update(if (phase == MotionEvent.ACTION_UP) { End } else { Move }, x: x, y: y, time: time) {
                action => game.apply(action)
            }
            if (!stepped) {
                match (effect) {
                    case NoAction => return
                    case MoveOrTurn =>
                        invalidate()
                        return
                    case Drop => ()
                }
            }
            refresh()
        }
    }

    public override func onDetachedFromWindow(): Unit {
        pauseGame()
        removeCallbacks(this)
        super.onDetachedFromWindow()
    }

    public override func onWindowFocusChanged(focused: Bool): Unit {
        super.onWindowFocusChanged(focused)
        if (!focused) { pauseGame() }
    }

    public override func onSizeChanged(w: Int32, h: Int32, oldW: Int32, oldH: Int32): Unit {
        super.onSizeChanged(w, h, oldW, oldH)
        painter.resize(w, h)
        gesture = None
        positionControls()
    }

    public override func onTouchEvent(event: ?MotionEvent): Bool {
        if (!playing) { return false }
        let e = event ?? return false
        let phase = e.getActionMasked()
        let scale = Float64(ui.density)
        touch(if (phase == MotionEvent.ACTION_POINTER_DOWN) { MotionEvent.ACTION_CANCEL } else { phase },
            Float64(e.getX()) / scale, Float64(e.getY()) / scale, Float64(e.getEventTime()) / 1000.0,
            Float64(painter.fieldWidth) / (10.0 * scale), Float64(getWidth()) / (2.0 * scale))
        return true
    }

    public override func onDraw(target: ?Canvas): Unit {
        painter.draw(target ?? return, game, screen)
    }

    private let game = GameSession()
    private var screen = MenuState.Title
    private var settings = GameSettings()
    private var gesture: ?BoardGesture = None

    private func refresh() {
        if (let GameOver <- game.state) {
            match (screen) {
                case Playing | PauseMenu => screen = Result
                case _ => ()
            }
        }
        if (let Playing <- screen) {
            if (let Some(delay) <- game.nextStep) {
                removeCallbacks(this)
                if (!playing) {
                    playing = true
                    removeAllViews()
                    let pause = ui.button("Ⅱ", PEACH, this, ID_PAUSE)
                    pause.setTypeface(Typeface.DEFAULT_BOLD)
                    pause.setContentDescription(caption("Pause"))
                    addView(pause, ui.dp(48), ui.dp(48))
                    positionControls()
                }
                invalidate()
                postDelayed(this, (delay.toNanoseconds() + NANOS_PER_MILLISECOND - 1) / NANOS_PER_MILLISECOND)
            }
            return
        }
        gesture = None
        removeCallbacks(this)
        playing = false
        removeAllViews()
        showMenu()
        positionControls()
        invalidate()
    }

    private func positionControls() {
        let child = getChildAt(0) ?? return;
        if (playing) {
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
        match {
            case id == ID_PLAY => play()
            case id == ID_HELP => help()
            case id == ID_SETTINGS => preferences()
            case id == ID_BACK => cancelMenu()
            case id == ID_DRAG => changeSetting(true)
            case id == ID_SWIPE => changeSetting(false)
            case id == ID_RESUME => resumeGame()
            case id == ID_LEAVE => leave()
            case id == ID_PAUSE => pauseGame()
            case _ => ()
        }
    }

    private func showMenu() {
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
                ui.label(card, "SCORE ${game.score}", 22)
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
