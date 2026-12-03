@NonProduct
features {}
package tetris

enum Tetromino {
    | I
    | O
    | T
    | S
    | Z
    | J
    | L
    | Empty
}

class Tetris {
    private static const WIDTH = 10
    private static const HEIGHT = 20

    init() {
        this(Array(WIDTH * HEIGHT, repeat: Empty))
    }

    private Tetris(private let cells: Array<Tetromino>) {}
}
