const std = @import("std");
const solution = @import("solution.zig");

test "sumRange excludes the end" {
    try std.testing.expectEqual(@as(u64, 10), solution.sumRange(0, 5));
    try std.testing.expectEqual(@as(u64, 12), solution.sumRange(3, 6));
    try std.testing.expectEqual(@as(u64, 3), solution.sumRange(3, 4));
}

test "sumRange of empty and reversed ranges" {
    try std.testing.expectEqual(@as(u64, 0), solution.sumRange(5, 5));
    try std.testing.expectEqual(@as(u64, 0), solution.sumRange(6, 3));
}

test "sumRange exceeds u32" {
    try std.testing.expectEqual(@as(u64, 4_999_950_000), solution.sumRange(0, 100_000));
}

test "countMultiples counts divisible values" {
    try std.testing.expectEqual(@as(u32, 3), solution.countMultiples(10, 3));
    try std.testing.expectEqual(@as(u32, 3), solution.countMultiples(15, 5));
    try std.testing.expectEqual(@as(u32, 10), solution.countMultiples(10, 1));
}

test "countMultiples with no matches" {
    try std.testing.expectEqual(@as(u32, 0), solution.countMultiples(0, 5));
    try std.testing.expectEqual(@as(u32, 0), solution.countMultiples(4, 5));
}

test "factorial of small values" {
    try std.testing.expectEqual(@as(u64, 1), solution.factorial(0));
    try std.testing.expectEqual(@as(u64, 1), solution.factorial(1));
    try std.testing.expectEqual(@as(u64, 120), solution.factorial(5));
}

test "factorial of 20" {
    try std.testing.expectEqual(@as(u64, 2_432_902_008_176_640_000), solution.factorial(20));
}

test "sumOfSquares of small values" {
    try std.testing.expectEqual(@as(u64, 0), solution.sumOfSquares(0));
    try std.testing.expectEqual(@as(u64, 1), solution.sumOfSquares(1));
    try std.testing.expectEqual(@as(u64, 14), solution.sumOfSquares(3));
    try std.testing.expectEqual(@as(u64, 385), solution.sumOfSquares(10));
}

test "sumOfSquares exceeds u32" {
    try std.testing.expectEqual(@as(u64, 333_833_500), solution.sumOfSquares(1000));
    try std.testing.expectEqual(@as(u64, 333_338_333_350_000), solution.sumOfSquares(100_000));
}
