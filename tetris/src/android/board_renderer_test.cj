features {os.android}
package tetris

import tetris.game.*
import tetris.ui.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
private class BoardRendererTest {
    private var verticalLines = 0
    private var horizontalLines = 0

    @TestCase
    private func scalesTheGridToScreenDensity() {
        // arrange
        let session = GameSession()
        session.newGame()
        let canvas = BoardCanvas(
            { left, top, right, bottom =>
                if (right - left < bottom - top) {
                    verticalLines++
                    @Expect(1.5f32, right - left)
                } else {
                    horizontalLines++
                    @Expect(1.5f32, bottom - top)
                }
            },
            { _, _, _, _, _, _ => }
        )

        // act
        BoardRenderer().draw(canvas, session, 300, 606, 3.0f32)

        // assert
        @Expect(WIDTH - 1, verticalLines)
        @Expect(HEIGHT - 1, horizontalLines)
    }
}
