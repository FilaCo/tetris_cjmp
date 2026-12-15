package tetris_ios

import tetris.GameAction
import std.collection.ArrayList
import std.unittest.*
import std.unittest.testmacro.*

@Test
private class BoardGestureTest {
    @TestCase[left in [true, false]]
    private func tapTurnsTowardTouchedSide(left: Bool) {
        // arrange
        let x = if (left) { 40.0 } else { 160.0 }
        let gesture = BoardGesture(x: x, y: 100.0, startTime: 0.0, cellSize: 20.0, midX: 100.0)
        let actions = ArrayList<GameAction>()

        // act
        gesture.update(End, x: x + 2.0, y: 100.0, time: 0.1) { action => actions.add(action) }

        // assert
        @Assert(1, actions.size)
        let clockwise = if (let RotateCw <- actions[0]) { true } else { false }
        let counterclockwise = if (let RotateCcw <- actions[0]) { true } else { false }
        @Expect(!left, clockwise)
        @Expect(left, counterclockwise)
    }

    @TestCase[fast in [true, false]]
    private func downwardDragChoosesOneKindOfDrop(fast: Bool) {
        // arrange
        let gesture = BoardGesture(x: 100.0, y: 100.0, startTime: 0.0, cellSize: 20.0, midX: 100.0)
        let actions = ArrayList<GameAction>()
        let endTime = if (fast) { 0.12 } else { 0.4 }

        // act
        gesture.update(Move, x: 100.0, y: 130.0, time: 0.08) { action => actions.add(action) }
        gesture.update(End, x: 100.0, y: 160.0, time: endTime) { action => actions.add(action) }

        // assert
        @Assert(if (fast) { 1 } else { 3 }, actions.size)
        for (action in actions) {
            let correct = match (action) {
                case HardDrop => fast
                case SoftDrop => !fast
                case _ => false
            }
            @Expect(correct)
        }
    }

    @TestCase
    private func diagonalDragKeepsItsHorizontalAxis() {
        // arrange
        let gesture = BoardGesture(x: 100.0, y: 100.0, startTime: 0.0, cellSize: 20.0, midX: 100.0)
        let actions = ArrayList<GameAction>()

        // act
        gesture.update(Move, x: 143.0, y: 105.0, time: 0.1) { action => actions.add(action) }
        gesture.update(End, x: 123.0, y: 180.0, time: 0.2) { action => actions.add(action) }

        // assert
        @Assert(3, actions.size)
        @Expect(if (let MoveRight <- actions[0]) { true } else { false })
        @Expect(if (let MoveRight <- actions[1]) { true } else { false })
        @Expect(if (let MoveLeft <- actions[2]) { true } else { false })
    }

    @TestCase
    private func upwardSwipeProducesNoAction() {
        // arrange
        let gesture = BoardGesture(x: 100.0, y: 100.0, startTime: 0.0, cellSize: 20.0, midX: 100.0)
        let actions = ArrayList<GameAction>()

        // act
        gesture.update(Move, x: 100.0, y: 70.0, time: 0.1) { action => actions.add(action) }
        gesture.update(End, x: 100.0, y: 40.0, time: 0.2) { action => actions.add(action) }

        // assert
        @Expect(0, actions.size)
    }
}
