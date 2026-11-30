const std = @import("std");
const solution = @import("solution.zig");

test "squareOf squares small values" {
    try std.testing.expectEqual(@as(u16, 0), solution.squareOf(0));
    try std.testing.expectEqual(@as(u16, 1), solution.squareOf(1));
    try std.testing.expectEqual(@as(u16, 144), solution.squareOf(12));
}

test "squareOf squares the largest byte" {
    try std.testing.expectEqual(@as(u16, 65_025), solution.squareOf(255));
}

test "bitsSet counts set bits" {
    try std.testing.expectEqual(@as(u4, 0), solution.bitsSet(0));
    try std.testing.expectEqual(@as(u4, 1), solution.bitsSet(0x80));
    try std.testing.expectEqual(@as(u4, 4), solution.bitsSet(0b1010_1010));
    try std.testing.expectEqual(@as(u4, 8), solution.bitsSet(0xFF));
}

test "fibonacci starts with 0 and 1" {
    try std.testing.expectEqual(@as(u64, 0), solution.fibonacci(0));
    try std.testing.expectEqual(@as(u64, 1), solution.fibonacci(1));
    try std.testing.expectEqual(@as(u64, 1), solution.fibonacci(2));
}

test "fibonacci returns later values" {
    try std.testing.expectEqual(@as(u64, 55), solution.fibonacci(10));
    try std.testing.expectEqual(@as(u64, 12_586_269_025), solution.fibonacci(50));
}

test "fibonacci returns the largest value that fits in u64" {
    try std.testing.expectEqual(@as(u64, 12_200_160_415_121_876_738), solution.fibonacci(93));
}

test "crc8 matches the standard check value" {
    try std.testing.expectEqual(@as(u8, 0xF4), solution.crc8("123456789"));
}

test "crc8 hashes short inputs" {
    try std.testing.expectEqual(@as(u8, 0xC0), solution.crc8("A"));
    try std.testing.expectEqual(@as(u8, 0xF3), solution.crc8(&.{0xFF}));
    try std.testing.expectEqual(@as(u8, 0x92), solution.crc8("hello"));
}

test "crc8 of empty and zero input is zero" {
    try std.testing.expectEqual(@as(u8, 0), solution.crc8(""));
    try std.testing.expectEqual(@as(u8, 0), solution.crc8(&.{0}));
}
