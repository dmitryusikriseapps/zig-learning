const std = @import("std");
const solution = @import("solution.zig");

test "sign of negative, zero and positive values" {
    try std.testing.expectEqual(@as(i2, -1), solution.sign(-5));
    try std.testing.expectEqual(@as(i2, 0), solution.sign(0));
    try std.testing.expectEqual(@as(i2, 1), solution.sign(7));
}

test "sign of the i32 extremes" {
    try std.testing.expectEqual(@as(i2, -1), solution.sign(-2_147_483_648));
    try std.testing.expectEqual(@as(i2, 1), solution.sign(2_147_483_647));
}

test "clamp keeps values inside the range" {
    try std.testing.expectEqual(@as(i32, 5), solution.clamp(5, 0, 10));
    try std.testing.expectEqual(@as(i32, 0), solution.clamp(0, 0, 10));
    try std.testing.expectEqual(@as(i32, 10), solution.clamp(10, 0, 10));
}

test "clamp limits values outside the range" {
    try std.testing.expectEqual(@as(i32, 0), solution.clamp(-3, 0, 10));
    try std.testing.expectEqual(@as(i32, 10), solution.clamp(15, 0, 10));
    try std.testing.expectEqual(@as(i32, -1), solution.clamp(-2_147_483_648, -1, 1));
}

test "clamp with an empty-width range" {
    try std.testing.expectEqual(@as(i32, 4), solution.clamp(-100, 4, 4));
    try std.testing.expectEqual(@as(i32, 4), solution.clamp(100, 4, 4));
}

test "max3 finds the largest value in any position" {
    try std.testing.expectEqual(@as(i32, 3), solution.max3(1, 2, 3));
    try std.testing.expectEqual(@as(i32, 3), solution.max3(3, 2, 1));
    try std.testing.expectEqual(@as(i32, 3), solution.max3(2, 3, 1));
}

test "max3 with equal and extreme values" {
    try std.testing.expectEqual(@as(i32, -5), solution.max3(-5, -5, -5));
    try std.testing.expectEqual(@as(i32, 2_147_483_647), solution.max3(-2_147_483_648, 2_147_483_647, 0));
}

test "absDiff in both orders" {
    try std.testing.expectEqual(@as(u32, 7), solution.absDiff(10, 3));
    try std.testing.expectEqual(@as(u32, 7), solution.absDiff(3, 10));
    try std.testing.expectEqual(@as(u32, 0), solution.absDiff(5, 5));
}

test "absDiff does not overflow" {
    try std.testing.expectEqual(@as(u32, 0xFFFF_FFFF), solution.absDiff(0, 0xFFFF_FFFF));
    try std.testing.expectEqual(@as(u32, 0xFFFF_FFFF), solution.absDiff(0xFFFF_FFFF, 0));
}

test "isLeapYear for ordinary years" {
    try std.testing.expect(solution.isLeapYear(2024));
    try std.testing.expect(!solution.isLeapYear(2023));
}

test "isLeapYear for century years" {
    try std.testing.expect(!solution.isLeapYear(1900));
    try std.testing.expect(solution.isLeapYear(2000));
    try std.testing.expect(solution.isLeapYear(0));
}
