const std = @import("std");
const solution = @import("solution.zig");

test "digitSum of small values" {
    try std.testing.expectEqual(@as(u32, 0), solution.digitSum(0));
    try std.testing.expectEqual(@as(u32, 7), solution.digitSum(7));
    try std.testing.expectEqual(@as(u32, 15), solution.digitSum(12_345));
    try std.testing.expectEqual(@as(u32, 1), solution.digitSum(1_000_000));
}

test "digitSum of the largest u64" {
    try std.testing.expectEqual(@as(u32, 87), solution.digitSum(18_446_744_073_709_551_615));
}

test "gcd of common values" {
    try std.testing.expectEqual(@as(u64, 6), solution.gcd(12, 18));
    try std.testing.expectEqual(@as(u64, 6), solution.gcd(18, 12));
    try std.testing.expectEqual(@as(u64, 1), solution.gcd(17, 5));
    try std.testing.expectEqual(@as(u64, 21), solution.gcd(1071, 462));
}

test "gcd with zero" {
    try std.testing.expectEqual(@as(u64, 9), solution.gcd(0, 9));
    try std.testing.expectEqual(@as(u64, 9), solution.gcd(9, 0));
    try std.testing.expectEqual(@as(u64, 0), solution.gcd(0, 0));
}

test "gcd of the largest u64" {
    const max: u64 = 18_446_744_073_709_551_615;
    try std.testing.expectEqual(max, solution.gcd(max, max));
    try std.testing.expectEqual(@as(u64, 1), solution.gcd(max, max - 1));
}

test "collatzSteps from small starts" {
    try std.testing.expectEqual(@as(u32, 0), solution.collatzSteps(1));
    try std.testing.expectEqual(@as(u32, 1), solution.collatzSteps(2));
    try std.testing.expectEqual(@as(u32, 8), solution.collatzSteps(6));
    try std.testing.expectEqual(@as(u32, 16), solution.collatzSteps(7));
}

test "collatzSteps from a long chain" {
    try std.testing.expectEqual(@as(u32, 111), solution.collatzSteps(27));
}

test "reverseDigits reverses digits" {
    try std.testing.expectEqual(@as(u64, 0), solution.reverseDigits(0));
    try std.testing.expectEqual(@as(u64, 7), solution.reverseDigits(7));
    try std.testing.expectEqual(@as(u64, 54_321), solution.reverseDigits(12_345));
}

test "reverseDigits drops trailing zeros" {
    try std.testing.expectEqual(@as(u64, 21), solution.reverseDigits(1200));
    try std.testing.expectEqual(@as(u64, 1), solution.reverseDigits(1_000_000_000));
}

test "reverseDigits of the largest u32 exceeds u32" {
    try std.testing.expectEqual(@as(u64, 5_927_694_924), solution.reverseDigits(4_294_967_295));
}
