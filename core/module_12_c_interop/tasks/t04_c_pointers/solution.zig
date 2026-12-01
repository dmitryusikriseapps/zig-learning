/// Returns the sum of `values` computed by C.
pub fn sum(values: []const c_int) i64 {
    _ = values;
    @panic("TODO");
}

/// Returns a pointer to the first element equal to `needle` found by C, or `null`.
pub fn find(values: []c_int, needle: c_int) ?*c_int {
    _ = values;
    _ = needle;
    @panic("TODO");
}

/// Returns the index of the first element equal to `needle` found by C, or `null`.
pub fn indexOf(values: []c_int, needle: c_int) ?usize {
    _ = values;
    _ = needle;
    @panic("TODO");
}

/// Returns the index of the largest element found by C, or `null` for an empty slice.
pub fn maxIndex(values: []const c_int) ?usize {
    _ = values;
    @panic("TODO");
}

/// Sets `out[i]` to `start + i * step` with C.
pub fn fillRange(out: []c_int, start: c_int, step: c_int) void {
    _ = out;
    _ = start;
    _ = step;
    @panic("TODO");
}

/// Swaps the values `a` and `b` point to with C.
pub fn swap(a: *c_int, b: *c_int) void {
    _ = a;
    _ = b;
    @panic("TODO");
}

/// Returns the static table of C as a slice.
pub fn staticTable() []const c_int {
    @panic("TODO");
}
