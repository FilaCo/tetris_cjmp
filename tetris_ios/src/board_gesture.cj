package tetris_ios

import std.math.abs
import tetris.{GameAction, WIDTH, HEIGHT}

private const MAX_TAP_OFFSET = 8.0
private const MAX_TAP_SECONDS = 0.30
private const REVERSE_MARGIN = 0.1
private const MAX_FLICK_THRESHOLD = 22.0
private const MIN_FLICK_SPEED = 450.0

enum GestureState {
    | Move
    | End
}

enum GestureEffect {
    | NoAction
    | MoveOrTurn
    | Drop
}

/**
 * Tracks one contact. All distances use UIKit points and time uses seconds.
 */
class BoardGesture {
    init(x!: Float64, y!: Float64, startTime!: Float64, cellSize!: Float64, midX!: Float64,
        fullCell!: Bool = false, flickMillis!: Int64 = DEFAULT_FLICK_MS) {
        this(x: x, y: y, startTime: startTime, cellSize: cellSize, midX: midX, fullCell: fullCell,
            flickSeconds: Float64(flickMillis) / 1000.0, axis: Undecided, previousOffset: 0.0,
            remainder: 0.0, lastDirection: 0)
    }

    func update(
        state: GestureState, x!: Float64, y!: Float64, time!: Float64, apply!: (GameAction) -> Unit
    ): GestureEffect {
        if (cellSize <= 0.0) { return NoAction }

        let dx = x - this.x
        let dy = y - this.y
        let elapsed = time - startTime
        if (let Undecided <- axis) {
            if (max(abs(dx), abs(dy)) <= MAX_TAP_OFFSET) {
                if (let End <- state && elapsed <= MAX_TAP_SECONDS) {
                    apply(if (this.x < midX) { RotateCcw } else { RotateCw })
                    return MoveOrTurn
                }
                return NoAction
            }
            axis = if (abs(dx) > abs(dy)) { Horizontal } else { Vertical }
        }

        if (let Horizontal <- axis) {
            let columns = if (fullCell) { consumeSteps(dx) } else { halfCellSteps(dx) }
            if (columns == 0) { return NoAction }
            let direction = if (columns < 0) { MoveLeft } else { MoveRight }
            for (_ in 0..min(abs(columns), WIDTH)) {
                apply(direction)
            }
            MoveOrTurn
        } else {
            applyVerticalDrag(state, dy: dy, elapsed: elapsed, apply: apply)
        }
    }

    private BoardGesture(
        private let x!: Float64,
        private let y!: Float64,
        private let startTime!: Float64,
        private let cellSize!: Float64,
        private let midX!: Float64,
        private let fullCell!: Bool,
        private let flickSeconds!: Float64,
        private var axis!: DragAxis,
        private var previousOffset!: Float64,
        private var remainder!: Float64,
        private var lastDirection!: Int64
    ) {}

    private func applyVerticalDrag(
        state: GestureState, dy!: Float64, elapsed!: Float64, apply!: (GameAction) -> Unit
    ): GestureEffect {
        // Delay soft drops until a flick can be ruled out.
        if (flickSeconds > 0.0 && elapsed <= flickSeconds) {
            if (let Move <- state) { return NoAction }
            if (dy >= min(cellSize, MAX_FLICK_THRESHOLD) && dy >= MIN_FLICK_SPEED * elapsed) {
                apply(HardDrop)
                return Drop
            }
        }

        let downwardOffset = max(dy, 0.0)
        let rows = max(consumeSteps(downwardOffset), 0)
        if (rows == 0) { return NoAction }
        for (_ in 0..min(rows, HEIGHT)) {
            apply(SoftDrop)
        }
        Drop
    }

    private func halfCellSteps(offset: Float64) {
        let delta = offset - previousOffset
        let direction = if (delta < 0.0) { -1 } else { 1 }
        let gap = abs(delta) - cellSize * 0.5
        if (gap < 0.0) { return 0 }

        // Ignore small reversals near the boundary when the finger lifts.
        if (lastDirection == -direction && gap < REVERSE_MARGIN * cellSize) {
            return 0
        }

        let steps = direction * (1 + Int64(gap / cellSize))
        previousOffset += Float64(steps) * cellSize
        lastDirection = direction
        steps
    }

    private func consumeSteps(offset: Float64) {
        let delta = offset - previousOffset
        previousOffset = offset

        if (delta * remainder < 0.0) { remainder = 0.0 }
        remainder += delta

        let whole = Int64(remainder / cellSize)
        remainder -= Float64(whole) * cellSize
        whole
    }
}

private enum DragAxis {
    | Undecided
    | Horizontal
    | Vertical
}
