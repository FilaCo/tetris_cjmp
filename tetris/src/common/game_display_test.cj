@NonProduct
features {}
package tetris

import std.unittest.*
import std.unittest.testmacro.*
import tetris.game.*
import tetris.ui.*

@Test
private class GameDisplayTest {
    @TestCase
    func boardOnlySkipsPendingHudChanges() {
        // arrange
        let hud = GameHUD()
        let display = GameDisplay(HudView.create(hud))
        let state = ViewState()
        state.scoreChanged = true
        state.scoreText = "120"
        state.previews[0].changed = true
        state.previews[0].kind = CellKind.T

        // act
        display.render(ViewChanges(board: true), state)

        // assert
        @Expect(1, hud.redraws)
        @Expect("", hud.score)
        @Expect("", hud.captions[0])
    }

    @TestCase
    func updatesOnlyChangedWidgets() {
        // arrange
        let hud = GameHUD()
        let display = GameDisplay(HudView.create(hud))
        let state = ViewState()
        state.scoreChanged = true
        state.scoreText = "120"
        state.previews[1].changed = true
        state.previews[1].kind = CellKind.L

        // act
        display.render(ViewChanges(hud: true), state)

        // assert
        @Expect(0, hud.redraws)
        @Expect("120", hud.score)
        @Expect("", hud.captions[0])
        @Expect("Piece 2, L", hud.captions[1])
        @Expect("", hud.captions[2])
    }
}
