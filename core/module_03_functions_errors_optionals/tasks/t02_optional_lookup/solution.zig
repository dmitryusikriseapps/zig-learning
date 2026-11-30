/// Returns the index of the first `needle` in `haystack`, or `null`.
pub fn indexOf(haystack: []const u8, needle: u8) ?usize {
    _ = haystack;
    _ = needle;
    @panic("TODO");
}

/// Returns the index of the last `needle` in `haystack`, or `null`.
pub fn lastIndexOf(haystack: []const u8, needle: u8) ?usize {
    _ = haystack;
    _ = needle;
    @panic("TODO");
}

/// Returns the largest element of `values`, or `null` when `values` is empty.
pub fn maxValue(values: []const i32) ?i32 {
    _ = values;
    @panic("TODO");
}

/// Returns the index of the first `needle` in `haystack`, or `haystack.len` when `needle` is absent.
pub fn indexOrEnd(haystack: []const u8, needle: u8) usize {
    _ = haystack;
    _ = needle;
    @panic("TODO");
}

/// Returns the index of the first `needle` in `haystack`. Callers guarantee `needle` is present.
pub fn indexOfPresent(haystack: []const u8, needle: u8) usize {
    _ = haystack;
    _ = needle;
    @panic("TODO");
}

/// Returns the largest element of `values`, limited to at most `cap` when `cap` is not `null`;
/// `null` when `values` is empty.
pub fn cappedMax(values: []const i32, cap: ?i32) ?i32 {
    _ = values;
    _ = cap;
    @panic("TODO");
}
