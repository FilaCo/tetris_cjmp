@NonProduct
features {}
package tetris

class GameSession {
    func newGame(): Unit {}

    func apply(action: GameAction): Unit {}

    func advance(elapsed: Duration): Unit {}
}
