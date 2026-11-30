const std = @import("std");
const solution = @import("solution.zig");
const Fixed = solution.Fixed;

const max_fixed: Fixed = 2_147_483_647;
const min_fixed: Fixed = -2_147_483_648;

test "fromInt scales integers" {
    try std.testing.expectEqual(@as(Fixed, 0), solution.fromInt(0));
    try std.testing.expectEqual(@as(Fixed, 65_536), solution.fromInt(1));
    try std.testing.expectEqual(@as(Fixed, -65_536), solution.fromInt(-1));
}

test "fromInt covers the full i16 range" {
    try std.testing.expectEqual(@as(Fixed, 2_147_418_112), solution.fromInt(32_767));
    try std.testing.expectEqual(min_fixed, solution.fromInt(-32_768));
}

test "toInt rounds toward negative infinity" {
    try std.testing.expectEqual(@as(i16, 1), solution.toInt(98_304));
    try std.testing.expectEqual(@as(i16, -2), solution.toInt(-98_304));
    try std.testing.expectEqual(@as(i16, -1), solution.toInt(-1));
    try std.testing.expectEqual(@as(i16, 0), solution.toInt(65_535));
}

test "toInt handles the Fixed extremes" {
    try std.testing.expectEqual(@as(i16, 32_767), solution.toInt(max_fixed));
    try std.testing.expectEqual(@as(i16, -32_768), solution.toInt(min_fixed));
}

test "fromFloat converts exact values" {
    try std.testing.expectEqual(@as(Fixed, 98_304), solution.fromFloat(1.5));
    try std.testing.expectEqual(@as(Fixed, -16_384), solution.fromFloat(-0.25));
    try std.testing.expectEqual(@as(Fixed, 0), solution.fromFloat(0));
}

test "fromFloat rounds to the nearest step" {
    try std.testing.expectEqual(@as(Fixed, 1), solution.fromFloat(0.00001));
    try std.testing.expectEqual(@as(Fixed, 0), solution.fromFloat(0.000001));
    try std.testing.expectEqual(@as(Fixed, 1), solution.fromFloat(0.5 / 65_536.0));
    try std.testing.expectEqual(@as(Fixed, -1), solution.fromFloat(-0.5 / 65_536.0));
}

test "toFloat returns exact values" {
    try std.testing.expectEqual(@as(f64, 1.5), solution.toFloat(98_304));
    try std.testing.expectEqual(@as(f64, -0.25), solution.toFloat(-16_384));
    try std.testing.expectEqual(@as(f64, 1.0 / 65_536.0), solution.toFloat(1));
    try std.testing.expectEqual(@as(f64, -32_768), solution.toFloat(min_fixed));
}

test "add sums within range" {
    try std.testing.expectEqual(solution.fromInt(3), solution.add(solution.fromInt(1), solution.fromInt(2)));
    try std.testing.expectEqual(@as(Fixed, 32_768), solution.add(98_304, -65_536));
}

test "add clamps to the Fixed range" {
    try std.testing.expectEqual(max_fixed, solution.add(max_fixed, 1));
    try std.testing.expectEqual(min_fixed, solution.add(min_fixed, -1));
}

test "mul multiplies within range" {
    try std.testing.expectEqual(solution.fromInt(3), solution.mul(98_304, solution.fromInt(2)));
    try std.testing.expectEqual(solution.fromInt(-3), solution.mul(-98_304, solution.fromInt(2)));
    try std.testing.expectEqual(@as(Fixed, 16_384), solution.mul(32_768, 32_768));
}

test "mul rounds toward negative infinity" {
    try std.testing.expectEqual(@as(Fixed, 0), solution.mul(1, 1));
    try std.testing.expectEqual(@as(Fixed, -1), solution.mul(-1, 1));
}

test "mul clamps to the Fixed range" {
    try std.testing.expectEqual(max_fixed, solution.mul(solution.fromInt(300), solution.fromInt(300)));
    try std.testing.expectEqual(min_fixed, solution.mul(solution.fromInt(-300), solution.fromInt(300)));
    try std.testing.expectEqual(max_fixed, solution.mul(min_fixed, min_fixed));
}

test "div divides exactly" {
    try std.testing.expectEqual(@as(Fixed, 98_304), solution.div(solution.fromInt(3), solution.fromInt(2)));
    try std.testing.expectEqual(@as(Fixed, -229_376), solution.div(solution.fromInt(7), solution.fromInt(-2)));
}

test "div rounds toward zero" {
    try std.testing.expectEqual(@as(Fixed, 21_845), solution.div(solution.fromInt(1), solution.fromInt(3)));
    try std.testing.expectEqual(@as(Fixed, -21_845), solution.div(solution.fromInt(-1), solution.fromInt(3)));
}

test "div does not overflow in the intermediate product" {
    try std.testing.expectEqual(solution.fromInt(16_384), solution.div(solution.fromInt(32_767), 131_068));
}
