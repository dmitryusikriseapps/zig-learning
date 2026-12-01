/// Number of elements processed together as one vector.
pub const lanes = 8;

/// Returns the sum of `values` without overflow.
pub fn sum(values: []const i32) i64 {
    _ = values;
    @panic("TODO");
}

/// Returns the dot product of `a` and `b`.
pub fn dot(a: []const f32, b: []const f32) error{LengthMismatch}!f32 {
    _ = a;
    _ = b;
    @panic("TODO");
}

/// Multiplies every element of `values` by `factor` in place.
pub fn scale(values: []f32, factor: f32) void {
    _ = values;
    _ = factor;
    @panic("TODO");
}

/// Returns the largest element of `values`, or `null` when it is empty.
pub fn maxValue(values: []const i32) ?i32 {
    _ = values;
    @panic("TODO");
}

/// Returns how many bytes of `bytes` equal `needle`.
pub fn countEqual(bytes: []const u8, needle: u8) usize {
    _ = bytes;
    _ = needle;
    @panic("TODO");
}

/// Returns whether every element of `values` is less than `limit`.
pub fn allBelow(values: []const u32, limit: u32) bool {
    _ = values;
    _ = limit;
    @panic("TODO");
}
