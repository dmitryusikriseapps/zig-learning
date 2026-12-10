const std = @import("std");

/// Returns the smallest multiple of `alignment` that is at least `value`.
pub fn alignForward(value: usize, alignment: usize) usize {
    _ = value;
    _ = alignment;
    @panic("TODO");
}

/// Returns `part` as a whole percentage of `whole`, rounded down and limited to `100`.
pub fn percentOf(part: u64, whole: u64) u7 {
    _ = part;
    _ = whole;
    @panic("TODO");
}

/// Returns an array of `count` copies of `byte`. `inline` lets the return type use `count`.
pub inline fn filled(byte: u8, count: usize) [count]u8 {
    _ = byte;
    @panic("TODO");
}

/// Number of runtime calls to `reverseBits`.
pub var table_lookups: usize = 0;

/// `reverse_table[i]` is `i` with its bits reversed, built at compile time with `reverseBits`.
pub const reverse_table: [256]u8 = @splat(0); // TODO: build it at compile time with `reverseBits`.

/// Returns `byte` with its bits in reverse order: computed at compile time, read from
/// `reverse_table` at runtime.
pub fn reverseBits(byte: u8) u8 {
    _ = byte;
    @panic("TODO");
}
