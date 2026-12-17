@NonProduct
features {}
package tetris.game

/**
 * Player input that a game session can handle.
 */
public enum GameAction {
    /**
     * Request a move one column to the left.
     */
    | MoveLeft
    /**
     * Request a move one column to the right.
     */
    | MoveRight
    /**
     * Request a clockwise turn.
     */
    | RotateCw
    /**
     * Request a counter clockwise turn.
     */
    | RotateCcw
    /**
     * Request a faster descent.
     */
    | SoftDrop
    /**
     * Request an immediate drop to the landing position.
     */
    | HardDrop
    /**
     * Request a pause in play.
     */
    | Pause
    /**
     * Request continued play after a pause.
     */
    | Resume
}
