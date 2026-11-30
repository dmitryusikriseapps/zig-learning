/// Returns the two elements of `pair` in reverse order.
pub fn swap(pair: struct { u8, u8 }) struct { u8, u8 } {
    _ = pair;
    @panic("TODO");
}

/// Returns `a` and `b` in ascending order.
pub fn sortPair(a: i32, b: i32) struct { i32, i32 } {
    _ = a;
    _ = b;
    @panic("TODO");
}

/// Returns hours, minutes and seconds of `total_seconds`.
pub fn splitDuration(total_seconds: u32) struct { u32, u6, u6 } {
    _ = total_seconds;
    @panic("TODO");
}

/// Returns the total number of seconds of hours, minutes and seconds.
pub fn joinDuration(parts: struct { u32, u6, u6 }) u64 {
    _ = parts;
    @panic("TODO");
}

/// Returns the smallest and largest element of `values`.
pub fn minMax(values: []const i32) error{Empty}!struct { i32, i32 } {
    _ = values;
    @panic("TODO");
}
