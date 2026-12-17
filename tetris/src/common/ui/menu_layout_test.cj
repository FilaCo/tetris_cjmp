@NonProduct
features {}
package tetris.ui

import std.unittest.*
import std.unittest.testmacro.*

@Test
private class MenuLayoutTest {
    @TestCase
    private func titleUsesSafeOriginAndCardUsesLocalCoordinates() {
        // arrange
        let safe = BoardRect(10.0, 30.0, 400.0, 720.0)

        // act
        let title = MenuLayout(safe, 3, title: true, hasDetail: false)
        let pause = MenuLayout(safe, 4, title: false, hasDetail: false)
        let help = MenuLayout(safe, 1, title: false, hasDetail: true)
        let result = MenuLayout(safe, 2, title: false, hasDetail: true)

        // assert
        @Expect(278.0, title.logoY)
        @Expect(390.0, title.buttons[0].y)
        @Expect(538.0, title.buttons[2].y)
        @Expect(title.buttons[0].x, pause.card.x + pause.buttons[0].x)
        @Expect(287.0, pause.buttons[3].y)
        @Expect(help.detail.y + help.detail.height < help.buttons[0].y)
        @Expect(result.detail.y + result.detail.height < result.buttons[0].y)
    }

    @TestCase
    private func scrollingMenuLimitsWidthAndKeepsMargins() {
        // arrange
        let narrow = 320.0
        let wide = 640.0

        // act
        let margin = ScrollMenuLayout.inset(narrow)
        let width = wide - 2.0 * ScrollMenuLayout.inset(wide)

        // assert
        @Expect(16.0, margin)
        @Expect(344.0, width)
    }
}
