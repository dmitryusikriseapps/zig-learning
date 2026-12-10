//! Checked integer arithmetic.

const std = @import("std");

/// Errors of the checked operations.
pub const Error = error{ Overflow, DivisionByZero };

/// Returns `a + b`, or `error.Overflow`.
pub fn add(a: i64, b: i64) Error!i64 {
    const sum, const overflow = @addWithOverflow(a, b);
    return if (overflow == 1) error.Overflow else sum;
}

/// Returns `a - b`, or `error.Overflow`.
pub fn sub(a: i64, b: i64) Error!i64 {
    const difference, const overflow = @subWithOverflow(a, b);
    return if (overflow == 1) error.Overflow else difference;
}

/// Returns `a * b`, or `error.Overflow`.
pub fn mul(a: i64, b: i64) Error!i64 {
    const product, const overflow = @mulWithOverflow(a, b);
    return if (overflow == 1) error.Overflow else product;
}

/// Returns `a / b` rounded toward zero, `error.DivisionByZero` or `error.Overflow`.
pub fn div(a: i64, b: i64) Error!i64 {
    if (b == 0) return error.DivisionByZero;
    if (a == std.math.minInt(i64) and b == -1) return error.Overflow;
    return @divTrunc(a, b);
}

test "checked operations" {
    try std.testing.expectEqual(@as(i64, 5), try add(2, 3));
    try std.testing.expectError(error.Overflow, add(std.math.maxInt(i64), 1));
    try std.testing.expectEqual(@as(i64, -3), try div(-7, 2));
    try std.testing.expectError(error.DivisionByZero, div(1, 0));
    try std.testing.expectError(error.Overflow, div(std.math.minInt(i64), -1));
}
