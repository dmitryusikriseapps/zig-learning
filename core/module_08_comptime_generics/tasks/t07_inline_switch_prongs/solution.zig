/// Integer width selector; the tag value indexes `width_types`.
pub const Width = enum { byte, half, word, double };

/// Integer type selected by each `Width`.
pub const width_types = [_]type{ u8, u16, u32, u64 };

/// Numeric or boolean value.
pub const Value = union(enum) {
    int: i64,
    uint: u64,
    float: f64,
    boolean: bool,
};

/// Returns the largest value of the integer type that `width` selects.
pub fn maxForWidth(width: Width) u64 {
    _ = width;
    @panic("TODO");
}

/// Returns the low bits of `value` that fit in the integer type that `width` selects.
pub fn truncateTo(width: Width, value: u64) u64 {
    _ = width;
    _ = value;
    @panic("TODO");
}

/// Returns whether a numeric payload equals `0`, or whether a `boolean` payload is `false`.
pub fn isZero(value: Value) bool {
    _ = value;
    @panic("TODO");
}

/// Returns a numeric payload as `f64`, and a `boolean` payload as `1` or `0`.
pub fn toF64(value: Value) f64 {
    _ = value;
    @panic("TODO");
}
