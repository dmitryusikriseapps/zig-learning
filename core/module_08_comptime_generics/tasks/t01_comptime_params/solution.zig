/// Returns the larger of `a` and `b`.
pub fn maxOf(comptime T: type, a: T, b: T) T {
    _ = a;
    _ = b;
    @panic("TODO");
}

/// Returns `base` raised to `exponent`; `power(0, x)` is `1`.
pub fn power(comptime exponent: u8, base: i64) i64 {
    _ = exponent;
    _ = base;
    @panic("TODO");
}

/// Returns a `T` with its lowest `width` bits set.
pub fn bitMask(comptime T: type, comptime width: u16) T {
    _ = width;
    @panic("TODO");
}

/// Returns an array of `n` copies of `value`.
pub fn fill(comptime T: type, comptime n: usize, value: T) [n]T {
    _ = value;
    @panic("TODO");
}

/// Returns the sum of `values`.
pub fn sumArray(comptime n: usize, values: [n]i32) i64 {
    _ = values;
    @panic("TODO");
}
