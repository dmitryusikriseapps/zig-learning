const std = @import("std");
const solution = @import("solution.zig");

test "parseDigit converts every digit" {
    try std.testing.expectEqual(@as(u4, 0), try solution.parseDigit('0'));
    try std.testing.expectEqual(@as(u4, 5), try solution.parseDigit('5'));
    try std.testing.expectEqual(@as(u4, 9), try solution.parseDigit('9'));
}

test "parseDigit rejects non-digits" {
    try std.testing.expectError(error.InvalidCharacter, solution.parseDigit('a'));
    try std.testing.expectError(error.InvalidCharacter, solution.parseDigit('/'));
    try std.testing.expectError(error.InvalidCharacter, solution.parseDigit(':'));
    try std.testing.expectError(error.InvalidCharacter, solution.parseDigit(' '));
}

test "parseU16 parses decimal numbers" {
    try std.testing.expectEqual(@as(u16, 0), try solution.parseU16("0"));
    try std.testing.expectEqual(@as(u16, 42), try solution.parseU16("42"));
    try std.testing.expectEqual(@as(u16, 7), try solution.parseU16("0007"));
    try std.testing.expectEqual(@as(u16, 65_535), try solution.parseU16("65535"));
}

test "parseU16 rejects empty text" {
    try std.testing.expectError(error.Empty, solution.parseU16(""));
}

test "parseU16 rejects invalid characters" {
    try std.testing.expectError(error.InvalidCharacter, solution.parseU16("12a"));
    try std.testing.expectError(error.InvalidCharacter, solution.parseU16("-1"));
    try std.testing.expectError(error.InvalidCharacter, solution.parseU16("+1"));
    try std.testing.expectError(error.InvalidCharacter, solution.parseU16(" 1"));
    try std.testing.expectError(error.InvalidCharacter, solution.parseU16("a99999"));
}

test "parseU16 rejects values above 65535" {
    try std.testing.expectError(error.Overflow, solution.parseU16("65536"));
    try std.testing.expectError(error.Overflow, solution.parseU16("99999"));
    try std.testing.expectError(error.Overflow, solution.parseU16("100000000000000000000"));
}

test "parseU16 returns the first error from the left" {
    try std.testing.expectError(error.Overflow, solution.parseU16("70000x"));
    try std.testing.expectError(error.InvalidCharacter, solution.parseU16("7x0000"));
}

test "addDecimal adds two numbers" {
    try std.testing.expectEqual(@as(u16, 5), try solution.addDecimal("2", "3"));
    try std.testing.expectEqual(@as(u16, 65_535), try solution.addDecimal("65000", "535"));
    try std.testing.expectEqual(@as(u16, 0), try solution.addDecimal("0", "00"));
}

test "addDecimal propagates parse errors" {
    try std.testing.expectError(error.Empty, solution.addDecimal("", "1"));
    try std.testing.expectError(error.Empty, solution.addDecimal("1", ""));
    try std.testing.expectError(error.InvalidCharacter, solution.addDecimal("1", "x"));
    try std.testing.expectError(error.Overflow, solution.addDecimal("70000", "1"));
}

test "addDecimal propagates the error of the first operand first" {
    try std.testing.expectError(error.InvalidCharacter, solution.addDecimal("x", ""));
    try std.testing.expectError(error.Empty, solution.addDecimal("", "70000"));
}

test "addDecimal reports an overflowing sum" {
    try std.testing.expectError(error.Overflow, solution.addDecimal("65535", "1"));
    try std.testing.expectError(error.Overflow, solution.addDecimal("40000", "40000"));
}
