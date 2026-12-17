features {user.tetris.apple, os.darwin}
package tetris.ui

import std.time.MonoTime
import std.unittest.*
import std.unittest.testmacro.*
import tetris.game.*

@Test
private class GameViewModelTest {
    @TestCase
    private func titleNavigationDoesNotStartTheClock() {
        // arrange
        let model = GameViewModel()

        // act
        let back = model.send(GoBack)
        model.send(OpenHelp)
        let help = model.screen
        model.send(GoBack)
        model.send(OpenSettings)
        let changed = model.send(ToggleDrag)
        model.send(CycleFlick)
        model.send(GoBack)

        // assert
        @Expect(if (let Unchanged <- back) { true } else { false })
        @Expect(if (let Help <- help) { true } else { false })
        @Expect(if (let SettingsChanged <- changed) { true } else { false })
        @Expect(model.settings.fullCell)
        @Expect(if (let Long <- model.settings.flickMode) { true } else { false })
        @Expect(if (let Title <- model.screen) { true } else { false })
        @Expect(model.game.nextStep.isNone())
    }

    @TestCase
    private func backPreservesClockAcrossPauseMenusAndCancelsTouch() {
        // arrange
        let model = GameViewModel()
        let start = MonoTime.now()
        model.send(PlayGame, now: start)
        let interval = model.game.nextStep.getOrThrow()
        model.beginGesture(x: 0.0, y: 0.0, time: 0.0, cellSize: 20.0, midX: 100.0)

        // act
        model.send(GoBack, now: start + Duration.millisecond)
        model.send(OpenSettings)
        let settings = model.screen
        model.send(GoBack)
        model.send(PlayGame)
        let confirmation = model.screen
        let stale = model.tick(now: start + Duration.second)
        model.send(GoBack)
        model.send(GoBack, now: start + Duration.second)
        let touch = model.updateGesture(End, x: 0.0, y: 0.0, time: 0.1, now: start + Duration.second)

        // assert
        @Expect(if (let PauseSettings <- settings) { true } else { false })
        @Expect(if (let ConfirmRestart <- confirmation) { true } else { false })
        @Expect(if (let Unchanged <- stale) { true } else { false })
        @Expect(if (let Unchanged <- touch) { true } else { false })
        @Expect(if (let Playing <- model.screen) { true } else { false })
        @Expect(interval - Duration.millisecond, model.game.nextStep.getOrThrow())
    }

    @TestCase
    private func confirmedRestartResetsClockAndExitReturnsHome() {
        // arrange
        let model = GameViewModel()
        let start = MonoTime.now()
        model.send(PlayGame, now: start)
        let interval = model.game.nextStep.getOrThrow()
        model.send(PauseGame, now: start + Duration.millisecond)

        // act
        model.send(PlayGame)
        model.send(PlayGame, now: start + Duration.second)
        let reset = model.game.nextStep.getOrThrow()
        model.send(PauseGame, now: start + Duration.second)
        model.send(LeaveGame)
        let confirmation = model.screen
        model.send(LeaveGame)

        // assert
        @Expect(interval, reset)
        @Expect(if (let ConfirmExit <- confirmation) { true } else { false })
        @Expect(if (let Title <- model.screen) { true } else { false })
        @Expect(model.game.nextStep.isNone())
    }

    @TestCase
    private func gestureKeepsDeadlineUnlessGravityOrDropRuns() {
        // arrange
        let model = GameViewModel()
        let start = MonoTime.now()
        model.send(PlayGame, now: start)
        let deadline = start + model.game.nextStep.getOrThrow()
        model.beginGesture(x: 0.0, y: 0.0, time: 0.0, cellSize: 20.0, midX: 100.0)

        // act
        let early = model.tick(now: start + Duration.millisecond)
        let move = model.updateGesture(Move, x: 25.0, y: 0.0, time: 0.1, now: deadline - Duration.millisecond)
        let remaining = model.game.nextStep.getOrThrow()
        let step = model.updateGesture(End, x: 25.0, y: 0.0, time: 0.2, now: deadline)
        model.beginGesture(x: 0.0, y: 0.0, time: 1.0, cellSize: 20.0, midX: 100.0)
        let drop = model.updateGesture(End, x: 0.0, y: 100.0, time: 1.05, now: deadline)

        // assert
        @Expect(if (let TimerOnly <- early) { true } else { false })
        @Expect(if (let BoardOnly <- move) { true } else { false })
        @Expect(Duration.millisecond, remaining)
        @Expect(if (let SessionChanged <- step) { true } else { false })
        @Expect(if (let SessionChanged <- drop) { true } else { false })
    }

    @TestCase
    private func gameOverWhilePausingShowsResult() {
        // arrange
        let model = GameViewModel()
        let start = MonoTime.now()
        model.send(PlayGame, now: start)

        // act
        model.send(PauseGame, now: start + Duration.second * 3600)
        let result = model.screen
        model.send(GoBack)

        // assert
        @Expect(if (let Result <- result) { true } else { false })
        @Expect(if (let Title <- model.screen) { true } else { false })
        @Expect(model.game.nextStep.isNone())
    }
}
