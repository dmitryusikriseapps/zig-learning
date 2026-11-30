/// Returns the sum of `a[i] * b[i]`. Callers guarantee `a.len == b.len`.
pub fn dotProduct(a: []const i32, b: []const i32) i64 {
    _ = a;
    _ = b;
    @panic("TODO");
}

/// Returns the number of positions where `a` and `b` differ. Callers guarantee `a.len == b.len`.
pub fn hammingDistance(a: []const u8, b: []const u8) usize {
    _ = a;
    _ = b;
    @panic("TODO");
}

/// Returns the sum of `values[i] * (i + 1)`.
pub fn weightedSum(values: []const u32) u64 {
    _ = values;
    @panic("TODO");
}

/// Returns the index of the first occurrence of the largest value. Callers guarantee `values.len > 0`.
pub fn indexOfMax(values: []const i32) usize {
    _ = values;
    @panic("TODO");
}

/// Returns the number of indices `i >= 1` where `values[i] > values[i - 1]`.
pub fn countIncreases(values: []const i32) usize {
    _ = values;
    @panic("TODO");
}
