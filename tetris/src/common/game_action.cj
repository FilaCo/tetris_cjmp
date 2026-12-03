@NonProduct
features {}
package tetris

enum GameAction {
    | MoveLeft
    | MoveRight
    | RotateCw
    | SoftDrop
    | HardDrop
    | Pause
    | Resume
}
