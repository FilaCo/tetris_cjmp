package tetris_ios

import std.math.abs
import tetris.{GameAction, WIDTH, HEIGHT}

private const MAX_TAP_OFFSET = 8.0
private const MAX_TAP_SECONDS = 0.30
private const MAX_FLICK_SECONDS = 0.20
private const MIN_FLICK_SPEED = 450.0

enum GestureState {
    | Move
    | End
}

private enum DragAxis {
    | Undecided
    | Horizontal
    | Vertical
}

/**
 * Tracks one contact. All distances use UIKit points and time uses seconds.
 */
class BoardGesture {
    init(x!: Float64, y!: Float64, startTime!: Float64, cellSize!: Float64, midX!: Float64) {
        this(x: x, y: y, startTime: startTime, cellSize: cellSize, midX: midX,
            axis: Undecided, previousOffset: 0.0, remainder: 0.0)
    }

    func update(state: GestureState, x!: Float64, y!: Float64, time!: Float64, apply!: (GameAction) -> Unit) {
        if (cellSize <= 0.0) { return }

        let dx = x - this.x
        let dy = y - this.y
        let elapsed = time - startTime
        if (let Undecided <- axis) {
            if (max(abs(dx), abs(dy)) <= MAX_TAP_OFFSET) {
                if (let End <- state && elapsed <= MAX_TAP_SECONDS) {
                    apply(if (this.x < midX) { RotateCcw } else { RotateCw })
                }
                return
            }
            axis = if (abs(dx) > abs(dy)) { Horizontal } else { Vertical }
        }

        if (let Horizontal <- axis) {
            let columns = consumeSteps(dx)
            let direction = if (columns < 0) { MoveLeft } else { MoveRight }
            for (_ in 0..min(abs(columns), WIDTH)) {
                apply(direction)
            }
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
        private var axis!: DragAxis,
        private var previousOffset!: Float64,
        private var remainder!: Float64
    ) {}

    private func applyVerticalDrag(
        state: GestureState, dy!: Float64, elapsed!: Float64, apply!: (GameAction) -> Unit
    ) {
        // Delay soft drops until a flick can be ruled out.
        if (elapsed <= MAX_FLICK_SECONDS) {
            if (let Move <- state) { return }
            if (dy >= cellSize && dy >= MIN_FLICK_SPEED * elapsed) {
                apply(HardDrop)
                return
            }
        }

        let downwardOffset = max(dy, 0.0)
        let rows = max(consumeSteps(downwardOffset), 0)
        for (_ in 0..min(rows, HEIGHT)) {
            apply(SoftDrop)
        }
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
