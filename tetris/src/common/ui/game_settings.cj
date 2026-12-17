@NonProduct
features {}
package tetris.ui

private const LONG_FLICK_MS = 200

/**
 * Time allowed for a downward swipe to trigger an instant drop.
 */
protected enum FlickMode {
    | Short
    | Long
    | Disabled

    protected prop millis: Int64 {
        get() {
            match (this) {
                case Short => DEFAULT_FLICK_MS
                case Long => LONG_FLICK_MS
                case Disabled => 0
            }
        }
    }

    protected func next() {
        match (this) {
            case Short => Long
            case Long => Disabled
            case Disabled => Short
        }
    }
}

/**
 * Gesture preferences for the current game view.
 */
protected class GameSettings {
    protected GameSettings(private var fullCellDrag!: Bool = false, private var mode!: FlickMode = FlickMode.Short) {}

    protected prop fullCell: Bool { get() { fullCellDrag } }
    protected prop flickMode: FlickMode { get() { mode } }

    protected func toggleDrag() { fullCellDrag = !fullCellDrag }

    protected func cycleFlick() { mode = mode.next() }
}

/**
 * Preserve the original NSUserDefaults codes independently of menu order.
 */
protected const func encodeFlickMode(mode: FlickMode) {
    match (mode) {
        case Short => 0
        case Long => 1
        case Disabled => 2
    }
}

protected const func decodeFlickMode(code: Int64) {
    match (code) {
        case 1 => FlickMode.Long
        case 2 => FlickMode.Disabled
        case _ => FlickMode.Short
    }
}
