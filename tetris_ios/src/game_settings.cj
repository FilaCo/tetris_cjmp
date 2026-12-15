package tetris_ios

const DEFAULT_FLICK_MS = 120
private const LONG_FLICK_MS = 200

/**
 * Time allowed for a downward swipe to trigger an instant drop.
 */
enum FlickMode {
    | Short
    | Long
    | Disabled

    prop millis: Int64 {
        get() {
            match (this) {
                case Short => DEFAULT_FLICK_MS
                case Long => LONG_FLICK_MS
                case Disabled => 0
            }
        }
    }

    func next() {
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
class GameSettings {
    GameSettings(private var fullCellDrag!: Bool = false, private var mode!: FlickMode = FlickMode.Short) {}

    prop fullCell: Bool { get() { fullCellDrag } }
    prop flickMode: FlickMode { get() { mode } }

    func toggleDrag() { fullCellDrag = !fullCellDrag }

    func cycleFlick() { mode = mode.next() }
}

/**
 * Preserve the original NSUserDefaults codes independently of menu order.
 */
func encodeFlickMode(mode: FlickMode) {
    match (mode) {
        case Short => 0
        case Long => 1
        case Disabled => 2
    }
}

func decodeFlickMode(code: Int64) {
    match (code) {
        case 1 => FlickMode.Long
        case 2 => FlickMode.Disabled
        case _ => FlickMode.Short
    }
}
