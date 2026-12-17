@NonProduct
features {}
package tetris.ui

/**
 * Rectangle in the view's coordinate system, with the origin at the top left.
 */
public struct BoardRect {
    /**
     * Origin and extent in native drawing units.
     */
    public BoardRect(public let x: Float64, public let y: Float64,
        public let width: Float64, public let height: Float64) {}

    @Frozen
    func intersects(other: BoardRect) {
        x < other.x + other.width && x + width > other.x &&
            y < other.y + other.height && y + height > other.y
    }
}
