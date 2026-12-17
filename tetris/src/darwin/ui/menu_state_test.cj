features {user.tetris.apple, os.darwin}
package tetris.ui

import std.unittest.*
import std.unittest.testmacro.*

@Test
private class MenuStateTest {
    @TestCase
    private func settingsReturnToTheirEntryScreen() {
        // arrange
        let fromTitle = MenuState.Settings
        let fromPause = MenuState.PauseSettings

        // act
        let title = fromTitle.cancel()
        let paused = fromPause.cancel()

        // assert
        @Expect(if (let Title <- title) { true } else { false })
        @Expect(if (let PauseMenu <- paused) { true } else { false })
    }

    @TestCase
    private func liveGameRequiresConfirmation() {
        // arrange
        let paused = MenuState.PauseMenu

        // act
        let restart = paused.restart()
        let exit = paused.home()

        // assert
        @Expect(if (let ConfirmRestart <- restart) { true } else { false })
        @Expect(if (let ConfirmExit <- exit) { true } else { false })
        @Expect(if (let PauseMenu <- restart.cancel()) { true } else { false })
        @Expect(if (let PauseMenu <- exit.cancel()) { true } else { false })
        @Expect(if (let Playing <- restart.restart()) { true } else { false })
        @Expect(if (let Title <- exit.home()) { true } else { false })
    }

    @TestCase
    private func resultAllowsImmediateRestartOrExit() {
        // arrange
        let finished = MenuState.Result

        // act
        let next = finished.restart()
        let home = finished.home()

        // assert
        @Expect(if (let Playing <- next) { true } else { false })
        @Expect(if (let Title <- home) { true } else { false })
    }
}
