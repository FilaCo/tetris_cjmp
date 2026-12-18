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
        let display = GameDisplay(HostContext())
        let state = ViewState()
        state.scoreChanged = true
        state.scoreText = "120"
        state.previews[0].changed = true
        state.previews[0].kind = CellKind.T

        display.render(ViewChanges(board: true), state)

        @Expect(display.board.redraws, 1)
        @Expect(display.hud.score, "")
        @Expect(display.pieces[0].caption, "")
    }

    @TestCase
    func updatesOnlyChangedWidgets() {
        let display = GameDisplay(HostContext())
        let state = ViewState()
        state.scoreChanged = true
        state.scoreText = "120"
        state.previews[1].changed = true
        state.previews[1].kind = CellKind.L
        display.render(ViewChanges(hud: true), state)

        @Expect(display.board.redraws, 0)
        @Expect(display.hud.score, "120")
        @Expect(display.pieces[0].caption, "")
        @Expect(display.pieces[1].caption, "Piece 2, L")
        @Expect(display.pieces[2].caption, "")
    }
}
