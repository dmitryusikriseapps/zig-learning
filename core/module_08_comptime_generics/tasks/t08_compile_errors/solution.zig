/// Returns `(a + b) / 2` rounded down without overflowing. `T` must be an unsigned integer type.
pub fn midpoint(comptime T: type, a: T, b: T) T {
    _ = a;
    _ = b;
    @panic("TODO");
}

/// Returns the arithmetic mean of `values`, or `0` when empty. `T` must be `f32` or `f64`.
pub fn average(comptime T: type, values: []const T) T {
    _ = values;
    @panic("TODO");
}

/// Returns `index % size`. `size` must be a power of two.
pub fn wrapIndex(comptime size: usize, index: usize) usize {
    _ = size;
    _ = index;
    @panic("TODO");
}

/// Returns `value / divisor` rounded down. `divisor` must not be `0`.
pub fn divideBy(comptime divisor: u32, value: u32) u32 {
    _ = divisor;
    _ = value;
    @panic("TODO");
}
