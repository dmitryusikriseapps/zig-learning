//! Integer arithmetic with a build-time overflow policy.

const std = @import("std");
const options = @import("mathlib_options");

/// What `add` and `mul` do when the result does not fit in `i32`.
pub const overflow = options.overflow;

/// Returns `a + b`, wrapped or saturated according to `overflow`.
pub fn add(a: i32, b: i32) i32 {
    return switch (overflow) {
        .wrap => a +% b,
        .saturate => a +| b,
    };
}

/// Returns `a * b`, wrapped or saturated according to `overflow`.
pub fn mul(a: i32, b: i32) i32 {
    return switch (overflow) {
        .wrap => a *% b,
        .saturate => a *| b,
    };
}

test add {
    try std.testing.expectEqual(@as(i32, 5), add(2, 3));
    const expected: i32 = switch (overflow) {
        .wrap => std.math.minInt(i32),
        .saturate => std.math.maxInt(i32),
    };
    try std.testing.expectEqual(expected, add(std.math.maxInt(i32), 1));
}
