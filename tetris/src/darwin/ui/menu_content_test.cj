features {user.tetris.apple, os.darwin}
package tetris.ui

import std.unittest.*
import std.unittest.testmacro.*

@Test
private class MenuContentTest {
    @TestCase
    private func pauseButtonsDispatchTheDisplayedCommands() {
        // arrange
        let model = GameViewModel()
        let title = menuContent(model.screen, model.settings, 0).getOrThrow()

        // act
        model.send(title.buttons[0].action)
        let playing = menuContent(model.screen, model.settings, 0)
        model.send(PauseGame)
        let pause = menuContent(model.screen, model.settings, 0).getOrThrow()
        model.send(pause.buttons[1].action)
        let restart = menuContent(model.screen, model.settings, 0).getOrThrow()
        model.send(restart.buttons[1].action)
        model.send(pause.buttons[3].action)
        let quit = menuContent(model.screen, model.settings, 0).getOrThrow()
        model.send(quit.buttons[0].action)

        // assert
        @Expect(playing.isNone())
        @Expect(pause.overlay)
        @Expect("RESTART", pause.buttons[1].title)
        @Expect("RESTART?", restart.title)
        @Expect("QUIT GAME?", quit.title)
        @Expect(if (let Title <- model.screen) { true } else { false })
    }

    @TestCase
    private func settingsAndHelpReflectTheSamePreferences() {
        // arrange
        let settings = GameSettings(fullCellDrag: true, mode: FlickMode.Disabled)

        // act
        let home = menuContent(Settings, settings, 0).getOrThrow()
        let paused = menuContent(PauseSettings, settings, 0).getOrThrow()
        let help = menuContent(Help, settings, 0).getOrThrow()
        settings.cycleFlick()
        let enabled = menuContent(Help, settings, 0).getOrThrow()

        // assert
        @Expect(!home.overlay)
        @Expect(paused.overlay)
        @Expect("DRAG  FULL CELL", home.buttons[0].title)
        @Expect("HARD DROP SWIPE  OFF", paused.buttons[1].title)
        @Expect(help.detail + "\n\nSwipe down for an instant drop.", enabled.detail)
    }

    @TestCase
    private func resultIncludesTheFinalScore() {
        // arrange
        let settings = GameSettings()

        // act
        let content = menuContent(Result, settings, 420).getOrThrow()

        // assert
        @Expect(content.overlay)
        @Expect(content.result)
        @Expect("SCORE 420", content.detail)
        @Expect("PLAY AGAIN", content.buttons[0].title)
    }
}
