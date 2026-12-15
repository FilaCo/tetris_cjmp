package tetris_ios

import std.unittest.*
import std.unittest.testmacro.*
import tetris.{HEIGHT, WIDTH}

@Test
private class BoardLayoutTest {
    @TestCase
    private func skylineExtendsAboveTheOriginalField() {
        // arrange
        let strip = BoardLayout.skylineHeight(300.0)
        let bounds = box(x: 0.0, y: 0.0, width: 300.0, height: 600.0 + strip)

        // act
        let layout = BoardLayout.fitting(bounds)
        let hidden = layout.rect(col: 4, row: SKYLINE_OFFSET, width: 1, height: 1)
        let field = layout.rect(col: 0, row: 0, width: WIDTH, height: HEIGHT)

        // assert
        @Expect(6.0, strip)
        @Expect(30.0, layout.cellSize)
        @Expect(-24.0, hidden.origin.y)
        @Expect(120.0, hidden.origin.x)
        @Expect(strip, field.origin.y)
        @Expect(600.0, field.size.height)
    }
}
