/// Stores `a / b` in `quotient` and `a % b` in `remainder`.
pub fn divMod(a: u32, b: u32, quotient: *u32, remainder: *u32) void {
    _ = a;
    _ = b;
    _ = quotient;
    _ = remainder;
    @panic("TODO");
}

/// Stores the smallest and largest element and returns `true`; returns `false` for an empty slice.
pub fn minMax(items: []const i32, min_out: *i32, max_out: *i32) bool {
    _ = items;
    _ = min_out;
    _ = max_out;
    @panic("TODO");
}

/// Writes the decimal digits of `value` into `buffer` and returns the slice of `buffer` holding them.
pub fn formatDecimal(value: u32, buffer: *[10]u8) []const u8 {
    _ = value;
    _ = buffer;
    @panic("TODO");
}

/// Returns whichever of `a` or `b` is longer, `a` on a tie, without copying.
pub fn longerOf(a: []const u8, b: []const u8) []const u8 {
    _ = a;
    _ = b;
    @panic("TODO");
}
