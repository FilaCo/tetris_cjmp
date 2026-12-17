features {user.tetris.apple, os.darwin}
package tetris.game

import std.time.MonoTime
import std.unittest.*
import std.unittest.testmacro.*

@Test
private class GameClockTest {
    @TestCase
    private func carriesLateTickIntoNextStep() {
        // arrange
        let session = GameSession()
        let start = MonoTime.now()
        session.newGame(now: start)
        let interval = remaining(session)

        // act
        let early = session.tick(start + interval - Duration.millisecond)
        let late = session.tick(start + interval + Duration.millisecond)

        // assert
        @Expect(!early)
        @Expect(late)
        @Expect(interval - Duration.millisecond, remaining(session))
    }

    @TestCase
    private func ignoresInactiveTimeAndRespectsDropReset() {
        // arrange
        let session = GameSession()
        let start = MonoTime.now()
        session.newGame(now: start)
        let interval = remaining(session)
        session.apply(SoftDrop, at: start + Duration.millisecond)

        // act
        session.apply(Pause, at: start + Duration.millisecond * 2)
        let stopped = session.nextStep
        let resume = start + Duration.second * 60
        let inactive = session.tick(resume)
        session.apply(Resume, at: resume)
        let pending = remaining(session)
        let tick = session.tick(resume + interval - Duration.millisecond)

        // assert
        @Expect(stopped.isNone())
        @Expect(!inactive)
        @Expect(interval - Duration.millisecond, pending)
        @Expect(tick)
        @Expect(interval, remaining(session))
    }

    private func remaining(session: GameSession) {
        match (session.state) {
            case Running(time) => time
            case _ => throw IllegalStateException("Expected a running game")
        }
    }
}
