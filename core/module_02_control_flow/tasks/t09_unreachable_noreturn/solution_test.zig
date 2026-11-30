const std = @import("std");
const solution = @import("solution.zig");

test "daysUntilWeekend on weekdays" {
    try std.testing.expectEqual(@as(u3, 5), solution.daysUntilWeekend(1));
    try std.testing.expectEqual(@as(u3, 3), solution.daysUntilWeekend(3));
    try std.testing.expectEqual(@as(u3, 1), solution.daysUntilWeekend(5));
}

test "daysUntilWeekend on the weekend" {
    try std.testing.expectEqual(@as(u3, 0), solution.daysUntilWeekend(6));
    try std.testing.expectEqual(@as(u3, 0), solution.daysUntilWeekend(7));
}

test "hexDigitValue of decimal digits" {
    try std.testing.expectEqual(@as(u4, 0), solution.hexDigitValue('0'));
    try std.testing.expectEqual(@as(u4, 9), solution.hexDigitValue('9'));
}

test "hexDigitValue of letters in both cases" {
    try std.testing.expectEqual(@as(u4, 10), solution.hexDigitValue('a'));
    try std.testing.expectEqual(@as(u4, 15), solution.hexDigitValue('f'));
    try std.testing.expectEqual(@as(u4, 10), solution.hexDigitValue('A'));
    try std.testing.expectEqual(@as(u4, 15), solution.hexDigitValue('F'));
    try std.testing.expectEqual(@as(u4, 12), solution.hexDigitValue('c'));
}

test "smallestFactor of small values" {
    try std.testing.expectEqual(@as(u32, 2), solution.smallestFactor(2));
    try std.testing.expectEqual(@as(u32, 3), solution.smallestFactor(9));
    try std.testing.expectEqual(@as(u32, 7), solution.smallestFactor(91));
    try std.testing.expectEqual(@as(u32, 97), solution.smallestFactor(97));
}

test "smallestFactor of large values" {
    try std.testing.expectEqual(@as(u32, 3), solution.smallestFactor(4_294_967_295));
    try std.testing.expectEqual(@as(u32, 65_521), solution.smallestFactor(4_293_001_441));
}

test "smallestFactor of the largest u32 prime" {
    try std.testing.expectEqual(@as(u32, 4_294_967_291), solution.smallestFactor(4_294_967_291));
}

test "divide divides by non-zero values" {
    try std.testing.expectEqual(@as(u32, 3), solution.divide(7, 2));
    try std.testing.expectEqual(@as(u32, 0), solution.divide(0, 5));
    try std.testing.expectEqual(@as(u32, 0xFFFF_FFFF), solution.divide(0xFFFF_FFFF, 1));
}

test "halt never returns" {
    try std.testing.expectEqual(@as(u32, 1), solution.divide(1, 1));
    try std.testing.expect(@TypeOf(solution.halt) == fn () noreturn);
}
