@NonProduct
features {}
package tetris.ui

import tetris.game.*

/**
 * Work for native controls after the shared drawing state has been updated.
 */
protected struct ViewChanges {
    protected ViewChanges(protected let board!: Bool = false, protected let hud!: Bool = false,
        protected let menu!: Bool = false, protected let settings!: Bool = false) {}
}

/**
 * One per view. Native callbacks own the one-shot timer handle.
 */
protected class ViewState {
    protected ViewState(protected let board!: BoardRenderer = BoardRenderer()) {}
    protected let previews = Array(PREVIEW_COUNT, { _ => Preview() })
    protected var scoreText = "0"
    protected var scoreChanged = false

    protected func apply(update: ViewUpdate, model: GameViewModel, cancel: () -> Unit,
        start: (Duration) -> Unit): ViewChanges {
        match (update) {
            case Unchanged => ViewChanges()
            case BoardOnly =>
                board.capture(model.game)
                ViewChanges(board: true)
            case TimerOnly =>
                schedule(model.game.nextStep, cancel, start)
                ViewChanges()
            case MenuChanged => ViewChanges(menu: true)
            case SettingsChanged => ViewChanges(settings: true)
            case SessionChanged =>
                let game = model.game
                let wasPlaying = scheduled
                schedule(game.nextStep, cancel, start)
                board.capture(game)
                updateScore(game.score)
                for (i in 0..PREVIEW_COUNT) {
                    let (kind, mask) = game.preview(i)
                    previews[i].update(kind, mask)
                }
                ViewChanges(board: true, hud: true, menu: !scheduled || !wasPlaying)
        }
    }

    func updateScore(points: Int64) {
        scoreChanged = score != points
        if (scoreChanged) {
            score = points
            scoreText = points.toString()
        }
    }

    private var score = 0
    private var scheduled = false

    private func schedule(delay: ?Duration, cancel: () -> Unit, start: (Duration) -> Unit) {
        if (scheduled) { cancel() }
        scheduled = delay.isSome()
        if (let Some(time) <- delay) { start(time) }
    }
}
