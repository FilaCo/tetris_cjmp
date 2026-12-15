package tetris_ios

/**
 * A live game must stay paused while the player confirms leaving it.
 */
enum MenuState {
    | Title
    | Help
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
            case ConfirmExit | ConfirmRestart => PauseMenu
            case Help => Title
            case _ => this
        }
    }
}
