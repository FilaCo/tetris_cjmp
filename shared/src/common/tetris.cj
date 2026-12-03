@NonProduct
features {}
package shared

enum Tetromino {
    | I
    | O
    | T
    | S
    | Z
    | J
    | L
}

class Tetris {
    private static const WIDTH = 10
    private static const HEIGHT = 20

    public init() {
        this(Array(WIDTH * HEIGHT, repeat: false))
    }

    private Tetris(private let board: Array<Bool>) {}
}
