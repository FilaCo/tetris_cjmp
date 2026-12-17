@NonProduct
features {}
package tetris.ui

/**
 * Generic min and max duplicate std.core symbols during iOS module LTO.
 */
const func smaller(a: Int64, b: Int64) { if (a < b) { a } else { b } }
const func smaller(a: Float64, b: Float64) { if (a < b) { a } else { b } }
const func larger(a: Int64, b: Int64) { if (a > b) { a } else { b } }
const func larger(a: Float64, b: Float64) { if (a > b) { a } else { b } }
