@NonProduct
features {}
package tetris.ui

import tetris.game.*

/**
 * Default maximum duration of a downward flick in milliseconds.
 */
const DEFAULT_FLICK_MS = 120

private const MAX_TAP_OFFSET = 8.0
private const MAX_TAP_SECONDS = 0.30
private const REVERSE_MARGIN = 0.1
private const MAX_FLICK_THRESHOLD = 22.0
private const MIN_FLICK_SPEED = 450.0

/**
 * Phase of an already tracked touch.
 */
public enum GestureState {
    /**
     * The contact is still active.
     */
    | Move
    /**
     * The contact was released.
     */
    | End
}

/**
 * Tells the view whether to refresh the board or also reschedule gravity.
 */
public enum GestureEffect {
    /**
     * The sample produced no input.
     */
    | NoAction
    /**
     * Redraw without changing the gravity deadline.
     */
    | MoveOrTurn
    /**
     * Check the next step after a soft or hard drop.
     */
    | Drop
}

/**
 * Tracks one contact. All distances use points or dp and time uses seconds.
 */
public class BoardGesture {
    /**
     * Records the first contact and freezes the gesture thresholds until release.
     */
    public init(x!: Float64, y!: Float64, startTime!: Float64, cellSize!: Float64, midX!: Float64,
        fullCell!: Bool = false, flickMillis!: Int64 = DEFAULT_FLICK_MS) {
        this(x: x, y: y, startTime: startTime, cellSize: cellSize, midX: midX, fullCell: fullCell,
            flickSeconds: Float64(flickMillis) / 1000.0, axis: Undecided, previousOffset: 0.0,
            remainder: 0.0, lastDirection: 0)
    }

    /**
     * Applies actions for the latest sample of the tracked contact.
     */
    public func update(
        state: GestureState, x!: Float64, y!: Float64, time!: Float64, apply!: (GameAction) -> Unit
    ): GestureEffect {
        if (cellSize <= 0.0) { return NoAction }

        let dx = x - this.x
        let dy = y - this.y
        let elapsed = time - startTime
        if (let Undecided <- axis) {
            if (larger(magnitude(dx), magnitude(dy)) <= MAX_TAP_OFFSET) {
                if (let End <- state && elapsed <= MAX_TAP_SECONDS) {
                    apply(if (this.x < midX) { RotateCcw } else { RotateCw })
                    return MoveOrTurn
                }
                return NoAction
            }
            axis = if (magnitude(dx) > magnitude(dy)) { Horizontal } else { Vertical }
        }

        if (let Horizontal <- axis) {
            let columns = if (fullCell) { consumeSteps(dx) } else { halfCellSteps(dx) }
            if (columns == 0) { return NoAction }
            let direction = if (columns < 0) { MoveLeft } else { MoveRight }
            for (_ in 0..smaller(magnitude(columns), WIDTH)) {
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
            if (dy >= smaller(cellSize, MAX_FLICK_THRESHOLD) && dy >= MIN_FLICK_SPEED * elapsed) {
                apply(HardDrop)
                return Drop
            }
        }

        let downwardOffset = larger(dy, 0.0)
        let rows = larger(consumeSteps(downwardOffset), 0)
        if (rows == 0) { return NoAction }
        for (_ in 0..smaller(rows, HEIGHT)) {
            apply(SoftDrop)
        }
        Drop
    }

    private func halfCellSteps(offset: Float64) {
        let delta = offset - previousOffset
        let direction = if (delta < 0.0) { -1 } else { 1 }
        let gap = magnitude(delta) - cellSize * 0.5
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

/**
 * Avoid duplicate LTO symbols from frozen std.math.abs in the common source set.
 */
private const func magnitude(value: Float64) { if (value < 0.0) { -value } else { value } }
private const func magnitude(value: Int64) { if (value < 0) { -value } else { value } }
