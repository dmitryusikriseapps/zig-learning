const std = @import("std");
const solution = @import("solution.zig");

test "celsiusToFahrenheit converts reference points" {
    try std.testing.expectApproxEqAbs(@as(f32, 32), solution.celsiusToFahrenheit(0), 1e-4);
    try std.testing.expectApproxEqAbs(@as(f32, 212), solution.celsiusToFahrenheit(100), 1e-4);
    try std.testing.expectApproxEqAbs(@as(f32, 98.6), solution.celsiusToFahrenheit(37), 1e-4);
}

test "celsiusToFahrenheit meets at -40" {
    try std.testing.expectApproxEqAbs(@as(f32, -40), solution.celsiusToFahrenheit(-40), 1e-4);
}

test "mean3 keeps the fractional part" {
    try std.testing.expectApproxEqAbs(@as(f64, 7.0 / 3.0), solution.mean3(1, 2, 4), 1e-12);
    try std.testing.expectApproxEqAbs(@as(f64, -1.0 / 3.0), solution.mean3(-1, 0, 0), 1e-12);
    try std.testing.expectEqual(@as(f64, 2), solution.mean3(1, 2, 3));
}

test "mean3 does not overflow" {
    try std.testing.expectEqual(@as(f64, 2_147_483_647), solution.mean3(2_147_483_647, 2_147_483_647, 2_147_483_647));
    try std.testing.expectEqual(@as(f64, -2_147_483_648), solution.mean3(-2_147_483_648, -2_147_483_648, -2_147_483_648));
}

test "roundToInt rounds to nearest" {
    try std.testing.expectEqual(@as(i64, 2), solution.roundToInt(2.49));
    try std.testing.expectEqual(@as(i64, 3), solution.roundToInt(2.51));
    try std.testing.expectEqual(@as(i64, 0), solution.roundToInt(-0.4));
    try std.testing.expectEqual(@as(i64, -7), solution.roundToInt(-7.0));
}

test "roundToInt rounds halfway cases away from zero" {
    try std.testing.expectEqual(@as(i64, 3), solution.roundToInt(2.5));
    try std.testing.expectEqual(@as(i64, -3), solution.roundToInt(-2.5));
    try std.testing.expectEqual(@as(i64, 1), solution.roundToInt(0.5));
}

test "fractionalPart keeps the sign of the value" {
    try std.testing.expectEqual(@as(f64, 0.75), solution.fractionalPart(3.75));
    try std.testing.expectEqual(@as(f64, -0.75), solution.fractionalPart(-3.75));
    try std.testing.expectEqual(@as(f64, 0.5), solution.fractionalPart(0.5));
}

test "fractionalPart of a whole number is zero" {
    try std.testing.expectEqual(@as(f64, 0), solution.fractionalPart(5.0));
    try std.testing.expectEqual(@as(f64, 0), solution.fractionalPart(-12.0));
}

test "isNotANumber detects NaN only" {
    try std.testing.expect(solution.isNotANumber(std.math.nan(f64)));
    try std.testing.expect(!solution.isNotANumber(0));
    try std.testing.expect(!solution.isNotANumber(std.math.inf(f64)));
    try std.testing.expect(!solution.isNotANumber(-std.math.inf(f64)));
}

test "toHalf rounds to the nearest f16" {
    try std.testing.expectEqual(@as(f16, 1.0), solution.toHalf(1.0));
    try std.testing.expectEqual(@as(f16, 0.1), solution.toHalf(0.1));
    try std.testing.expectEqual(@as(f16, 65_504), solution.toHalf(65_504));
}

test "toHalf turns out-of-range values into infinity" {
    try std.testing.expectEqual(std.math.inf(f16), solution.toHalf(1e10));
    try std.testing.expectEqual(-std.math.inf(f16), solution.toHalf(-1e10));
}
