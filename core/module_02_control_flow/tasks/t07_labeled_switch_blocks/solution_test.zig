const std = @import("std");
const solution = @import("solution.zig");

test "classifyTriangle for valid triangles" {
    try std.testing.expectEqual(@as(u8, 'e'), solution.classifyTriangle(3, 3, 3));
    try std.testing.expectEqual(@as(u8, 'i'), solution.classifyTriangle(3, 3, 5));
    try std.testing.expectEqual(@as(u8, 'i'), solution.classifyTriangle(5, 3, 3));
    try std.testing.expectEqual(@as(u8, 'i'), solution.classifyTriangle(3, 5, 3));
    try std.testing.expectEqual(@as(u8, 's'), solution.classifyTriangle(3, 4, 5));
}

test "classifyTriangle for impossible triangles" {
    try std.testing.expectEqual(@as(u8, 'n'), solution.classifyTriangle(0, 0, 0));
    try std.testing.expectEqual(@as(u8, 'n'), solution.classifyTriangle(0, 4, 4));
    try std.testing.expectEqual(@as(u8, 'n'), solution.classifyTriangle(1, 2, 3));
    try std.testing.expectEqual(@as(u8, 'n'), solution.classifyTriangle(1, 1, 2));
    try std.testing.expectEqual(@as(u8, 'n'), solution.classifyTriangle(10, 2, 3));
}

test "classifyTriangle does not overflow" {
    const max: u32 = 0xFFFF_FFFF;
    try std.testing.expectEqual(@as(u8, 'e'), solution.classifyTriangle(max, max, max));
    try std.testing.expectEqual(@as(u8, 'i'), solution.classifyTriangle(max, max, 1));
    try std.testing.expectEqual(@as(u8, 's'), solution.classifyTriangle(max, max - 1, 2));
}

test "countWords counts separated words" {
    try std.testing.expectEqual(@as(usize, 1), solution.countWords("hello"));
    try std.testing.expectEqual(@as(usize, 2), solution.countWords("hello world"));
    try std.testing.expectEqual(@as(usize, 3), solution.countWords("  leading and trailing  "));
    try std.testing.expectEqual(@as(usize, 4), solution.countWords("tabs\tand\nnew\r\nlines"));
}

test "countWords of empty and blank text" {
    try std.testing.expectEqual(@as(usize, 0), solution.countWords(""));
    try std.testing.expectEqual(@as(usize, 0), solution.countWords(" \t\r\n "));
}

test "isDecimalNumber accepts numbers" {
    try std.testing.expect(solution.isDecimalNumber("0"));
    try std.testing.expect(solution.isDecimalNumber("007"));
    try std.testing.expect(solution.isDecimalNumber("-12"));
    try std.testing.expect(solution.isDecimalNumber("3.14"));
    try std.testing.expect(solution.isDecimalNumber("-0.5"));
}

test "isDecimalNumber rejects incomplete numbers" {
    try std.testing.expect(!solution.isDecimalNumber(""));
    try std.testing.expect(!solution.isDecimalNumber("-"));
    try std.testing.expect(!solution.isDecimalNumber(".5"));
    try std.testing.expect(!solution.isDecimalNumber("1."));
    try std.testing.expect(!solution.isDecimalNumber("-.5"));
}

test "isDecimalNumber rejects extra characters" {
    try std.testing.expect(!solution.isDecimalNumber("1.2.3"));
    try std.testing.expect(!solution.isDecimalNumber("--1"));
    try std.testing.expect(!solution.isDecimalNumber("1-2"));
    try std.testing.expect(!solution.isDecimalNumber("+1"));
    try std.testing.expect(!solution.isDecimalNumber("1 "));
    try std.testing.expect(!solution.isDecimalNumber("12a"));
}
