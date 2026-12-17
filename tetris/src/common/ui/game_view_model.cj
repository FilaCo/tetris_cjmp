@NonProduct
features {}
package tetris.ui

import std.time.MonoTime
import tetris.game.*

/**
 * Commands shared by native buttons and system navigation.
 */
protected enum MenuAction {
    | PlayGame
    | PauseGame
    | ResumeGame
    | LeaveGame
    | GoBack
    | OpenHelp
    | OpenSettings
    | ToggleDrag
    | CycleFlick
}

/**
 * Work the native view needs to perform after an input sample.
 */
protected enum ViewUpdate {
    | Unchanged
    | BoardOnly
    | SessionChanged
    | MenuChanged
    | SettingsChanged
    | TimerOnly
}

/**
 * One per native game screen. Views read the session for drawing and send all input here.
 */
protected class GameViewModel {
    protected let game = GameSession()

    protected GameViewModel(protected let settings!: GameSettings = GameSettings()) {}

    protected prop screen: MenuState { get() { current } }

    protected func send(action: MenuAction, now!: MonoTime = MonoTime.now()): ViewUpdate {
        match (action) {
            case PlayGame =>
                if (let Playing <- current) { return Unchanged }
                match (current.restart()) {
                    case Playing =>
                        game.newGame(now: now)
                        return updateSession()
                    case ConfirmRestart => return show(ConfirmRestart)
                    case _ => return Unchanged
                }
            case PauseGame =>
                if (let Playing <- current) {
                    game.apply(Pause, at: now)
                    return updateSession()
                }
            case ResumeGame =>
                if (let PauseMenu <- current) {
                    game.apply(Resume, at: now)
                    return updateSession()
                }
            case LeaveGame =>
                match (current) {
                    case PauseMenu | ConfirmExit | Result | Help => return show(current.home())
                    case _ => return Unchanged
                }
            case GoBack =>
                match (current) {
                    case Title => return Unchanged
                    case Playing => return send(PauseGame, now: now)
                    case PauseMenu => return send(ResumeGame, now: now)
                    case Result => return show(current.home())
                    case _ => return show(current.cancel())
                }
            case OpenHelp =>
                if (let Title <- current) { return show(Help) }
            case OpenSettings =>
                match (current) {
                    case Title => return show(Settings)
                    case PauseMenu => return show(PauseSettings)
                    case _ => return Unchanged
                }
            case ToggleDrag | CycleFlick =>
                match (current) {
                    case Settings | PauseSettings =>
                        if (let ToggleDrag <- action) { settings.toggleDrag() } else { settings.cycleFlick() }
                        return SettingsChanged
                    case _ => return Unchanged
                }
        }
        Unchanged
    }

    protected func tick(now!: MonoTime = MonoTime.now()): ViewUpdate {
        if (game.nextStep.isNone()) { return Unchanged }
        if (game.tick(now)) { return updateSession() }
        TimerOnly
    }

    protected func beginGesture(x!: Float64, y!: Float64, time!: Float64, cellSize!: Float64, midX!: Float64) {
        if (let Playing <- current) {
            gesture = BoardGesture(x: x, y: y, startTime: time, cellSize: cellSize, midX: midX,
                fullCell: settings.fullCell, flickMillis: settings.flickMode.millis)
        }
    }

    protected func cancelGesture() { gesture = None }

    protected func updateGesture(state: GestureState, x!: Float64, y!: Float64, time!: Float64,
        now!: MonoTime = MonoTime.now()): ViewUpdate {
        let active = gesture ?? return Unchanged
        if (let End <- state) { cancelGesture() }
        let stepped = game.tick(now)
        let effect = active.update(state, x: x, y: y, time: time) { action => game.apply(action) }
        if (stepped) { return updateSession() }

        // Moves and turns keep the existing gravity deadline.
        match (effect) {
            case NoAction => Unchanged
            case MoveOrTurn => BoardOnly
            case Drop => updateSession()
        }
    }

    private var current = MenuState.Title
    private var gesture: ?BoardGesture = None

    private func show(destination: MenuState) {
        cancelGesture()
        current = destination
        MenuChanged
    }

    private func updateSession() {
        current = match (game.state) {
            case Running(_) => Playing
            case Paused(_) => PauseMenu
            case GameOver => Result
            case Idle => Title
        }
        if (game.nextStep.isNone()) { cancelGesture() }
        SessionChanged
    }
}
