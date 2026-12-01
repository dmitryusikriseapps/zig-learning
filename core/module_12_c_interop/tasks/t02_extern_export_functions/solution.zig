/// Returns `value` clamped to `lo...hi` by the C function `clamp_int`.
pub fn clamp(value: i32, lo: i32, hi: i32) i32 {
    _ = value;
    _ = lo;
    _ = hi;
    @panic("TODO");
}

/// Returns the average of `values` computed by the C function `average`.
pub fn average(values: []const f64) f64 {
    _ = values;
    @panic("TODO");
}

/// Returns the checksum of `bytes` computed by the C function `checksum`.
pub fn checksum(bytes: []const u8) u32 {
    _ = bytes;
    @panic("TODO");
}

/// Returns `a + b + c` computed by the variadic C function `sum_ints`.
pub fn sum3(a: i32, b: i32, c: i32) i32 {
    _ = a;
    _ = b;
    _ = c;
    @panic("TODO");
}

/// Writes `<name>=<value>` into `buf` with libc `snprintf` and returns the written part of `buf`.
pub fn formatPair(buf: []u8, name: [:0]const u8, value: i32) error{NoSpaceLeft}![]u8 {
    _ = buf;
    _ = name;
    _ = value;
    @panic("TODO");
}

/// Called by C code: returns `value * 3`.
pub export fn zig_scale(value: c_int) c_int {
    _ = value;
    @panic("TODO");
}

/// Returns the sum of `zig_scale` over `values`, computed by the C function `sum_scaled`.
pub fn sumScaled(values: []const c_int) i64 {
    _ = values;
    @panic("TODO");
}
