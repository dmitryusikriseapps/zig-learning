const std = @import("std");
const solution = @import("solution.zig");

test "divideTrunc rounds toward zero" {
    try std.testing.expectEqual(@as(i32, 3), solution.divideTrunc(7, 2));
    try std.testing.expectEqual(@as(i32, -3), solution.divideTrunc(-7, 2));
    try std.testing.expectEqual(@as(i32, -3), solution.divideTrunc(7, -2));
    try std.testing.expectEqual(@as(i32, 3), solution.divideTrunc(-7, -2));
    try std.testing.expectEqual(@as(i32, 2), solution.divideTrunc(6, 3));
}

test "divideFloor rounds toward negative infinity" {
    try std.testing.expectEqual(@as(i32, 3), solution.divideFloor(7, 2));
    try std.testing.expectEqual(@as(i32, -4), solution.divideFloor(-7, 2));
    try std.testing.expectEqual(@as(i32, -4), solution.divideFloor(7, -2));
    try std.testing.expectEqual(@as(i32, 3), solution.divideFloor(-7, -2));
    try std.testing.expectEqual(@as(i32, -2), solution.divideFloor(-6, 3));
}

test "divideCeil rounds toward positive infinity" {
    try std.testing.expectEqual(@as(i32, 4), solution.divideCeil(7, 2));
    try std.testing.expectEqual(@as(i32, -3), solution.divideCeil(-7, 2));
    try std.testing.expectEqual(@as(i32, -3), solution.divideCeil(7, -2));
    try std.testing.expectEqual(@as(i32, 4), solution.divideCeil(-7, -2));
    try std.testing.expectEqual(@as(i32, 2), solution.divideCeil(6, 3));
}

test "division handles the i32 extremes" {
    try std.testing.expectEqual(@as(i32, -2_147_483_648), solution.divideTrunc(-2_147_483_648, 1));
    try std.testing.expectEqual(@as(i32, 0), solution.divideFloor(0, -5));
    try std.testing.expectEqual(@as(i32, 1), solution.divideCeil(1, 2_147_483_647));
}

test "remainder takes the sign of the dividend" {
    try std.testing.expectEqual(@as(i32, 1), solution.remainder(7, 2));
    try std.testing.expectEqual(@as(i32, -1), solution.remainder(-7, 2));
    try std.testing.expectEqual(@as(i32, 1), solution.remainder(7, -2));
    try std.testing.expectEqual(@as(i32, -1), solution.remainder(-7, -2));
    try std.testing.expectEqual(@as(i32, 0), solution.remainder(-6, 3));
}

test "modulo takes the sign of the divisor" {
    try std.testing.expectEqual(@as(i32, 1), solution.modulo(7, 2));
    try std.testing.expectEqual(@as(i32, 1), solution.modulo(-7, 2));
    try std.testing.expectEqual(@as(i32, -1), solution.modulo(7, -2));
    try std.testing.expectEqual(@as(i32, -1), solution.modulo(-7, -2));
    try std.testing.expectEqual(@as(i32, 0), solution.modulo(-6, 3));
}

test "pagesNeeded rounds up to whole pages" {
    try std.testing.expectEqual(@as(u64, 0), solution.pagesNeeded(0, 4096));
    try std.testing.expectEqual(@as(u64, 1), solution.pagesNeeded(1, 4096));
    try std.testing.expectEqual(@as(u64, 1), solution.pagesNeeded(4096, 4096));
    try std.testing.expectEqual(@as(u64, 2), solution.pagesNeeded(4097, 4096));
    try std.testing.expectEqual(@as(u64, 7), solution.pagesNeeded(7, 1));
}

test "pagesNeeded does not overflow for the largest byte count" {
    try std.testing.expectEqual(@as(u64, 1 << 52), solution.pagesNeeded(0xFFFF_FFFF_FFFF_FFFF, 4096));
    try std.testing.expectEqual(@as(u64, 2), solution.pagesNeeded(0xFFFF_FFFF_FFFF_FFFF, 0x8000_0000_0000_0000));
}
