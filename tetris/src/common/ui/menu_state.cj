@NonProduct
features {}
package tetris.ui

/**
 * A live game must stay paused while the player confirms leaving it.
 */
protected enum MenuState {
    | Title
    | Help
    | Settings
    | PauseSettings
    | Playing
    | PauseMenu
    | Result
    | ConfirmRestart
    | ConfirmExit

    protected func restart() {
        match (this) {
            case PauseMenu => ConfirmRestart
            case ConfirmRestart | Result | Title => Playing
            case _ => this
        }
    }

    protected func home() {
        match (this) {
            case PauseMenu => ConfirmExit
            case ConfirmExit | Result | Help => Title
            case _ => this
        }
    }

    protected func cancel() {
        match (this) {
            case ConfirmExit | ConfirmRestart | PauseSettings => PauseMenu
            case Help | Settings => Title
            case _ => this
        }
    }
}
