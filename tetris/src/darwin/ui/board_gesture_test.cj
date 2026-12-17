features {user.tetris.apple, os.darwin}
package tetris.ui

import tetris.game.*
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

    @TestCase
    private func tapNearDividerUsesStartingSide() {
        // arrange
        let gesture = BoardGesture(x: 99.0, y: 40.0, startTime: 0.0, cellSize: 20.0, midX: 100.0)
        let actions = ArrayList<GameAction>()

        // act
        gesture.update(End, x: 102.0, y: 40.0, time: 0.1) { action => actions.add(action) }

        // assert
        @Assert(1, actions.size)
        @Expect(if (let RotateCcw <- actions[0]) { true } else { false })
    }

    @TestCase
    private func dragBeyondScreenEdgeKeepsMovingWithoutRotating() {
        // arrange
        let gesture = BoardGesture(x: 24.0, y: 40.0, startTime: 0.0, cellSize: 20.0, midX: 100.0)
        let actions = ArrayList<GameAction>()

        // act
        gesture.update(Move, x: 3.0, y: 40.0, time: 0.1) { action => actions.add(action) }
        gesture.update(End, x: -18.0, y: 40.0, time: 0.2) { action => actions.add(action) }

        // assert
        @Assert(2, actions.size)
        for (action in actions) {
            @Expect(if (let MoveLeft <- action) { true } else { false })
        }
    }

    @TestCase
    private func shortFlickDropsOnceEvenOnLargeBoards() {
        // arrange
        let gesture = BoardGesture(x: 90.0, y: 60.0, startTime: 0.0, cellSize: 44.0, midX: 100.0)
        let actions = ArrayList<GameAction>()

        // act
        gesture.update(Move, x: 90.0, y: 77.0, time: 0.02) { action => actions.add(action) }
        gesture.update(End, x: 90.0, y: 84.0, time: 0.04) { action => actions.add(action) }

        // assert
        @Assert(1, actions.size)
        @Expect(if (let HardDrop <- actions[0]) { true } else { false })
    }

    @TestCase[fast in [true, false]]
    private func downwardDragChoosesOneKindOfDrop(fast: Bool) {
        // arrange
        let gesture = BoardGesture(x: 100.0, y: 100.0, startTime: 0.0, cellSize: 20.0, midX: 100.0)
        let actions = ArrayList<GameAction>()
        let endTime = if (fast) { 0.12 } else { 0.4 }

        // act
        let pending = gesture.update(Move, x: 100.0, y: 130.0, time: 0.08) { action => actions.add(action) }
        let result = gesture.update(End, x: 100.0, y: 160.0, time: endTime) { action => actions.add(action) }

        // assert
        @Expect(if (let NoAction <- pending) { true } else { false })
        @Expect(if (let Drop <- result) { true } else { false })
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

    @TestCase
    private func halfCellMovesOnceWithoutJitterAtRelease() {
        // arrange
        let gesture = BoardGesture(x: 0.0, y: 0.0, startTime: 0.0, cellSize: 40.0, midX: 100.0)
        let actions = ArrayList<GameAction>()

        // act
        for (x in [20.0, 19.0, 59.0, 60.0]) {
            gesture.update(Move, x: x, y: 0.0, time: 0.1) { action => actions.add(action) }
        }
        gesture.update(End, x: 60.0, y: 0.0, time: 0.2) { action => actions.add(action) }

        // assert
        @Assert(2, actions.size)
        for (action in actions) {
            @Expect(if (let MoveRight <- action) { true } else { false })
        }
    }

    @TestCase[window in [0, 120, 200]]
    private func flickWindowControlsFirstSoftDrop(window: Int64) {
        // arrange
        let gesture = BoardGesture(x: 0.0, y: 0.0, startTime: 0.0, cellSize: 40.0,
            midX: 100.0, flickMillis: window)
        let actions = ArrayList<GameAction>()

        // act
        gesture.update(Move, x: 0.0, y: 40.0, time: 0.06) { action => actions.add(action) }
        let early = actions.size
        gesture.update(Move, x: 0.0, y: 60.0, time: 0.15) { action => actions.add(action) }
        let middle = actions.size
        gesture.update(End, x: 0.0, y: 80.0, time: 0.16) { action => actions.add(action) }

        // assert
        @Expect(if (window == 0) { 1 } else { 0 }, early)
        @Expect(if (window == 200) { 0 } else { 1 }, middle)
        @Assert(if (window == 200) { 1 } else { 2 }, actions.size)
        @Expect(window == 200, if (let HardDrop <- actions[0]) { true } else { false })
    }

    @TestCase
    private func onlyWholeHorizontalStepsRequestRedraw() {
        // arrange
        let gesture = BoardGesture(x: 0.0, y: 0.0, startTime: 0.0, cellSize: 20.0, midX: 100.0, fullCell: true)
        let actions = ArrayList<GameAction>()

        // act
        let partial = gesture.update(Move, x: 12.0, y: 0.0, time: 0.1) { action => actions.add(action) }
        let whole = gesture.update(Move, x: 20.0, y: 0.0, time: 0.2) { action => actions.add(action) }
        let release = gesture.update(End, x: 21.0, y: 0.0, time: 0.3) { action => actions.add(action) }

        // assert
        @Expect(1, actions.size)
        @Expect(if (let NoAction <- partial) { true } else { false })
        @Expect(if (let MoveOrTurn <- whole) { true } else { false })
        @Expect(if (let NoAction <- release) { true } else { false })
    }
}
