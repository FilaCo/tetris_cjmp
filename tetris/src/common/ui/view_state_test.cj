@NonProduct
features {}
package tetris.ui

import std.time.MonoTime
import std.unittest.*
import std.unittest.testmacro.*
import tetris.game.*

@Test
private class ViewStateTest {
    private var tiles = 0

    @TestCase
    private func movementKeepsTimerAndEarlyTickReplacesIt() {
        // arrange
        let view = ViewRecorder()
        let model = view.model
        let now = MonoTime.now()
        let first = view.render(model.send(PlayGame, now: now))
        let interval = view.delay
        let initialPreview = view.state.previews[0].changed

        // act
        let move = view.render(BoardOnly)
        let afterMove = view.events
        let early = view.render(model.tick(now: now + Duration.millisecond))
        let remaining = view.delay
        let step = view.render(model.tick(now: now + interval))

        // assert
        @Expect(first.board && first.hud && first.menu && initialPreview)
        @Expect(move.board && !move.menu && !move.hud)
        @Expect("start", afterMove)
        @Expect(!early.board && !early.menu && !early.hud)
        @Expect(interval - Duration.millisecond, remaining)
        @Expect(step.board && step.hud && !step.menu)
        @Expect(!view.state.previews[0].changed)
        @Expect("start-stop-start-stop-start", view.events)
    }

    @TestCase
    private func pauseStopsTimerThroughSettingsUntilResume() {
        // arrange
        let view = ViewRecorder()
        let model = view.model
        let now = MonoTime.now()
        view.render(model.send(PlayGame, now: now))

        // act
        let pause = view.render(model.send(PauseGame, now: now))
        let menu = view.render(model.send(OpenSettings))
        let settings = view.render(model.send(ToggleDrag))
        view.render(model.send(GoBack))
        let resume = view.render(model.send(ResumeGame, now: now))

        // assert
        @Expect(pause.menu && resume.menu)
        @Expect(menu.menu && !menu.board)
        @Expect(settings.settings && !settings.menu && !settings.board)
        @Expect("start-stop-start", view.events)
    }

    @TestCase
    private func scoreUpdatesOnlyOnChangeIncludingReset() {
        // arrange
        let state = ViewState()
        state.updateScore(100)
        let points = state.scoreText

        // act
        state.updateScore(100)
        let repeated = state.scoreChanged
        state.updateScore(0)

        // assert
        @Expect("100", points)
        @Expect(!repeated && state.scoreChanged)
        @Expect("0", state.scoreText)
    }

    @TestCase
    private func previewReusesShapeAtNewSize() {
        // arrange
        let preview = Preview()
        preview.update(CellKind.I, 0x000f)
        preview.update(CellKind.I, 0x000f)

        // act
        preview.draw(BoardRect(5.0, 0.0, 50.0, 50.0)) { i, frame =>
            @Expect(10.0 + Float64(i) * 10.0, frame.x)
            @Expect(20.0, frame.y)
            tiles++
        }
        preview.draw(BoardRect(0.0, 0.0, 100.0, 100.0)) { _, frame =>
            @Expect(20.0, frame.width)
            tiles++
        }

        // assert
        @Expect(!preview.changed)
        @Expect(2 * TILES_PER_PIECE, tiles)
    }
}

private class ViewRecorder {
    let state = ViewState()
    let model = GameViewModel()
    var delay = Duration.Zero
    var events = ""

    func render(update: ViewUpdate) {
        state.apply(update, model, { => events += "-stop-" }, { time =>
            events += "start"
            delay = time
        })
    }
}
