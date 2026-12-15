package tetris_ios

/**
 * A live game must stay paused while the player confirms leaving it.
 */
enum MenuState {
    | Title
    | Help
    | Settings
    | PauseSettings
    | Playing
    | PauseMenu
    | Result
    | ConfirmRestart
    | ConfirmExit

    func restart() {
        match (this) {
            case PauseMenu => ConfirmRestart
            case ConfirmRestart | Result | Title => Playing
            case _ => this
        }
    }

    func home() {
        match (this) {
            case PauseMenu => ConfirmExit
            case ConfirmExit | Result | Help => Title
            case _ => this
        }
    }

    func cancel() {
        match (this) {
            case ConfirmExit | ConfirmRestart | PauseSettings => PauseMenu
            case Help | Settings => Title
            case _ => this
        }
    }
}
