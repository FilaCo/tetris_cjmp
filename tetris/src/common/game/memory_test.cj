@NonProduct
features {}
package tetris.game

import std.runtime.*
import std.unittest.*
import std.unittest.testmacro.*

private const TABLE_COUNT = 131_072

/**
 * The runner subtracts readings around a batch and normalizes by the
 * invocation count. Accumulate one retained-heap delta per invocation.
 */
private class RetainedHeapPerTable <: Measurement {
    /**
     * Identifies the retained heap measurement in benchmark reports.
     */
    public prop name: String { get() { "RetainedHeapPerTable" } }
    /**
     * Reports bytes retained per lookup table.
     */
    public prop conversionTable: MeasurementUnitTable { get() { [(1.0, "B/table")] } }

    /**
     * Returns the cumulative heap delta for the runner.
     */
    public func measure(): Float64 { total }

    static var total = 0.0
}

@Test
@Measure[RetainedHeapPerTable()]
private class TableMemoryBench {
    init() { this(0) }

    private TableMemoryBench(private var checksum: Int64) {}

    private func sample<T>(allocate: () -> Array<T>, firstCell: (T) -> UInt16) {
        let before = liveHeapBytes()
        let tables = allocate()
        let after = liveHeapBytes()
        RetainedHeapPerTable.total += (Float64(after) - Float64(before)) / Float64(TABLE_COUNT)

        // Read after the second GC so the full container stays reachable.
        var sum = 0
        for (table in tables) {
            sum += Int64(firstCell(table))
        }
        checksum = sum
    }

    @Bench
    private func arrayTables() {
        sample(
            { => Array<Array<UInt16>>(TABLE_COUNT, { i => Array<UInt16>(PIECE_KEY_COUNT, repeat: UInt16(i % PIECE_KEY_COUNT)) }) },
            { table => table[0] }
        )
    }

    @Bench
    private func inlineTables() {
        sample(
            { => Array<FixedMaskTable>(TABLE_COUNT, { i => FixedMaskTable(repeat: UInt16(i % PIECE_KEY_COUNT)) }) },
            { table => table[0] }
        )
    }
}

private func liveHeapBytes() {
    let count = getGCCount()
    gc(heavy: true)
    // Wait for a completed collection so unreachable objects do not inflate the sample.
    while (getGCCount() == count || isGCRunning()) {
        sleep(Duration.millisecond)
    }
    getAllocatedHeapSize()
}
