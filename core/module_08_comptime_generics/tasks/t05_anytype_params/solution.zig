/// Returns the larger of `a` and `b`.
pub fn largest(a: anytype, b: @TypeOf(a)) @TypeOf(a) {
    _ = b;
    @panic("TODO");
}

/// Returns `value` limited to `[low, high]`.
pub fn clampTo(value: anytype, low: @TypeOf(value), high: @TypeOf(value)) @TypeOf(value) {
    _ = low;
    _ = high;
    @panic("TODO");
}

/// Exchanges the values that the pointers `a` and `b` point to.
pub fn swap(a: anytype, b: @TypeOf(a)) void {
    _ = b;
    @panic("TODO");
}

/// Returns the sum of the integers in `items`.
pub fn total(items: anytype) i64 {
    _ = items;
    @panic("TODO");
}

/// Returns how many elements of `items` are equal to `needle`.
pub fn countMatches(items: anytype, needle: anytype) usize {
    _ = items;
    _ = needle;
    @panic("TODO");
}
