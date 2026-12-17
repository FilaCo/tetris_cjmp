@NonProduct
features {}
package tetris.ui

protected struct MenuButton {
    protected MenuButton(protected let title: String, protected let color: Int64, protected let action: MenuAction) {}
}

/**
 * Built only when presenting a menu or changing a preference.
 */
protected struct MenuContent {
    protected MenuContent(protected let title: String, protected let buttons: Array<MenuButton>,
        protected let detail!: String = "", protected let overlay!: Bool = false,
        protected let result!: Bool = false) {}
}

protected func menuContent(screen: MenuState, settings: GameSettings, score: Int64): ?MenuContent {
    match (screen) {
        case Playing => None
        case Title => MenuContent("", [
            MenuButton("PLAY", MINT, PlayGame),
            MenuButton("HOW TO PLAY", LILAC, OpenHelp),
            MenuButton("SETTINGS", PEACH, OpenSettings)
        ])
        case Help =>
            let hint = if (settings.flickMode.millis > 0) { "\n\nSwipe down for an instant drop." } else { "" }
            MenuContent("HOW TO PLAY", [MenuButton("GOT IT", MINT, GoBack)],
                detail: "Tap the left or right half of the screen to rotate in that direction.\n\n" +
                    "Drag sideways to move.\nDrag down to lower the piece." + hint)
        case Settings | PauseSettings =>
            let paused = if (let PauseSettings <- screen) { true } else { false }
            let drag = if (settings.fullCell) { "FULL CELL" } else { "HALF CELL" }
            let millis = settings.flickMode.millis
            let swipe = if (millis == 0) { "OFF" } else { "${millis} MS" }
            MenuContent("SETTINGS", [
                MenuButton("DRAG  " + drag, PEACH, ToggleDrag),
                MenuButton("HARD DROP SWIPE  " + swipe, LILAC, CycleFlick),
                MenuButton("BACK", MINT, GoBack)
            ], overlay: paused)
        case PauseMenu => MenuContent("PAUSED", [
            MenuButton("RESUME", MINT, ResumeGame),
            MenuButton("RESTART", PEACH, PlayGame),
            MenuButton("SETTINGS", LILAC, OpenSettings),
            MenuButton("MAIN MENU", LILAC, LeaveGame)
        ], overlay: true)
        case Result => MenuContent("GAME OVER", [
            MenuButton("PLAY AGAIN", PEACH, PlayGame),
            MenuButton("MAIN MENU", LILAC, LeaveGame)
        ], detail: "SCORE ${score}", overlay: true, result: true)
        case ConfirmRestart | ConfirmExit =>
            let restart = if (let ConfirmRestart <- screen) { true } else { false }
            let confirm = if (restart) { MenuButton("RESTART", PEACH, PlayGame) } else {
                MenuButton("QUIT", PEACH, LeaveGame)
            }
            MenuContent(if (restart) { "RESTART?" } else { "QUIT GAME?" },
                [confirm, MenuButton("CANCEL", MINT, GoBack)],
                detail: "Your current game will be lost.", overlay: true)
    }
}
