@NonProduct
features {}
package tetris.ui

import tetris.game.*

/**
 * Requests whole rows for highlight changes and individual cells for other changes.
 */
public func invalidateChanges(before!: Array<UInt32>, after!: Array<UInt32>, previousHighlight!: UInt32,
    nextHighlight!: UInt32,
    invalidate!: (/*col*/ Int64, /*row*/ Int64, /*width*/ Int64) -> Unit): Unit {
    let highlightChanges = previousHighlight ^ nextHighlight
    for (row in 0..after.size) {
        if ((highlightChanges & (1u32 << row)) != 0) {
            invalidate(0, row, WIDTH)
            continue
        }

        let changed = before[row] ^ after[row]
        if (changed == 0) { continue }
        for (col in 0..WIDTH) {
            if (let Empty <- cellAt(changed, col)) { continue }
            invalidate(col, row, 1)
        }
    }
}
