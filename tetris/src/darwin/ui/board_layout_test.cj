features {user.tetris.apple, os.darwin}
package tetris.ui

import tetris.game.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
private class BoardLayoutTest {
    @TestCase
    private func skylineExtendsAboveTheOriginalField() {
        // arrange
        let strip = BoardLayout.skylineHeight(300.0)

        // act
        let layout = BoardLayout(0.0, 0.0, 300.0, 600.0 + strip)
        let hidden = layout.rect(col: 4, row: SKYLINE_OFFSET, width: 1, height: 1)
        let field = layout.rect(col: 0, row: 0, width: WIDTH, height: HEIGHT)

        // assert
        @Expect(6.0, strip)
        @Expect(30.0, layout.cellSize)
        @Expect(-24.0, hidden.y)
        @Expect(120.0, hidden.x)
        @Expect(strip, field.y)
        @Expect(600.0, field.height)
    }
}
