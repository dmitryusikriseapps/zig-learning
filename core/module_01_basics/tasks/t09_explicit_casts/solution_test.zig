const std = @import("std");
const solution = @import("solution.zig");

test "lowByte keeps the least significant byte" {
    try std.testing.expectEqual(@as(u8, 0xAB), solution.lowByte(0x1234_56AB));
    try std.testing.expectEqual(@as(u8, 0xFF), solution.lowByte(0xFF));
    try std.testing.expectEqual(@as(u8, 0), solution.lowByte(0xFFFF_FF00));
}

test "narrow keeps values that fit" {
    try std.testing.expectEqual(@as(u16, 0), solution.narrow(0));
    try std.testing.expectEqual(@as(u16, 300), solution.narrow(300));
    try std.testing.expectEqual(@as(u16, 65_535), solution.narrow(65_535));
}

test "asSigned reinterprets the bit pattern" {
    try std.testing.expectEqual(@as(i16, 5), solution.asSigned(5));
    try std.testing.expectEqual(@as(i16, 32_767), solution.asSigned(0x7FFF));
    try std.testing.expectEqual(@as(i16, -32_768), solution.asSigned(0x8000));
    try std.testing.expectEqual(@as(i16, -1), solution.asSigned(0xFFFF));
}

test "floatBits returns the IEEE-754 encoding" {
    try std.testing.expectEqual(@as(u32, 0x3F80_0000), solution.floatBits(1.0));
    try std.testing.expectEqual(@as(u32, 0xC000_0000), solution.floatBits(-2.0));
    try std.testing.expectEqual(@as(u32, 0x7F80_0000), solution.floatBits(std.math.inf(f32)));
}

test "floatBits distinguishes positive and negative zero" {
    try std.testing.expectEqual(@as(u32, 0), solution.floatBits(0.0));
    try std.testing.expectEqual(@as(u32, 0x8000_0000), solution.floatBits(-0.0));
}

test "fromFloatBits decodes the IEEE-754 encoding" {
    try std.testing.expectEqual(@as(f32, 1.0), solution.fromFloatBits(0x3F80_0000));
    try std.testing.expectEqual(@as(f32, -2.0), solution.fromFloatBits(0xC000_0000));
    try std.testing.expectEqual(@as(f32, 0.5), solution.fromFloatBits(0x3F00_0000));
}

test "fromFloatBits decodes NaN" {
    try std.testing.expect(std.math.isNan(solution.fromFloatBits(0x7FC0_0000)));
}

test "boolToBit converts both values" {
    try std.testing.expectEqual(@as(u1, 1), solution.boolToBit(true));
    try std.testing.expectEqual(@as(u1, 0), solution.boolToBit(false));
}

test "countTrue counts true arguments" {
    try std.testing.expectEqual(@as(u2, 0), solution.countTrue(false, false, false));
    try std.testing.expectEqual(@as(u2, 1), solution.countTrue(false, true, false));
    try std.testing.expectEqual(@as(u2, 2), solution.countTrue(true, false, true));
}

test "countTrue counts three true arguments" {
    try std.testing.expectEqual(@as(u2, 3), solution.countTrue(true, true, true));
}
