const math = @import("std").math;

/// Returns the index of the first `needle` in `haystack`, or `null`.
pub fn indexOf(haystack: []const u8, needle: u8) ?usize {
    var index: ?usize = null;

    for (haystack, 0..) |v, i| {
        if (v == needle) {
            index = i;
            break;
        }
    }

    return index;
}

/// Returns the index of the last `needle` in `haystack`, or `null`.
pub fn lastIndexOf(haystack: []const u8, needle: u8) ?usize {
    var index: ?usize = null;

    for (haystack, 0..) |v, i| {
        if (v == needle) {
            index = i;
        }
    }

    return index;
}

/// Returns the largest element of `values`, or `null` when `values` is empty.
pub fn maxValue(values: []const i32) ?i32 {
    if (values.len == 0) {
        return null;
    }

    var max_value: i32 = math.minInt(i32);

    for (values) |v| {
        if (v > max_value) {
            max_value = v;
        }
    }

    return max_value;
}

/// Returns the index of the first `needle` in `haystack`, or `haystack.len` when `needle` is absent.
pub fn indexOrEnd(haystack: []const u8, needle: u8) usize {
    return indexOf(haystack, needle) orelse haystack.len;
}

/// Returns the index of the first `needle` in `haystack`. Callers guarantee `needle` is present.
pub fn indexOfPresent(haystack: []const u8, needle: u8) usize {
    return indexOf(haystack, needle).?;
}

/// Returns the largest element of `values`, limited to at most `cap` when `cap` is not `null`;
/// `null` when `values` is empty.
pub fn cappedMax(values: []const i32, cap: ?i32) ?i32 {
    const max = maxValue(values) orelse return null;
    const limit = cap orelse return max;

    return @min(max, limit);
}
