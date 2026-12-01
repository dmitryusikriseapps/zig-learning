const std = @import("std");
const solution = @import("solution.zig");

test "toBig matches the big-endian byte order on any target" {
    try std.testing.expectEqual(std.mem.nativeToBig(u32, 0x1122_3344), solution.toBig(u32, 0x1122_3344));
    try std.testing.expectEqual(std.mem.nativeToBig(u16, 0xABCD), solution.toBig(u16, 0xABCD));
    try std.testing.expectEqual(std.mem.nativeToBig(u64, 0x0102_0304_0506_0708), solution.toBig(u64, 0x0102_0304_0506_0708));
    try std.testing.expectEqual(@as(u8, 0x7F), solution.toBig(u8, 0x7F));
}

test "toBig puts the most significant byte first in memory" {
    const big = solution.toBig(u32, 0x1122_3344);
    try std.testing.expectEqualSlices(u8, &.{ 0x11, 0x22, 0x33, 0x44 }, std.mem.asBytes(&big));
}

test "swapAll reverses the bytes of every element" {
    var words = [_]u32{ 0x1122_3344, 0, 0xFF00_00FF, 0x0000_00AB };
    solution.swapAll(u32, &words);
    try std.testing.expectEqualSlices(u32, &.{ 0x4433_2211, 0, 0xFF00_00FF, 0xAB00_0000 }, &words);
    var halves = [_]u16{ 0x1234, 0x00FF };
    solution.swapAll(u16, &halves);
    try std.testing.expectEqualSlices(u16, &.{ 0x3412, 0xFF00 }, &halves);
    var empty = [_]u64{};
    solution.swapAll(u64, &empty);
}

test "mirrorBytes reverses bits inside each byte" {
    try std.testing.expectEqual(@as(u32, 0x8000_0000), solution.mirrorBytes(0x0100_0000));
    try std.testing.expectEqual(@as(u32, 0x0000_0080), solution.mirrorBytes(0x0000_0001));
    try std.testing.expectEqual(@as(u32, 0x0F0F_0F0F), solution.mirrorBytes(0xF0F0_F0F0));
    try std.testing.expectEqual(@as(u32, 0x8040_C020), solution.mirrorBytes(0x0102_0304));
}

test "isBitPalindrome compares a value with its reverse" {
    try std.testing.expect(solution.isBitPalindrome(0));
    try std.testing.expect(solution.isBitPalindrome(0xFFFF));
    try std.testing.expect(solution.isBitPalindrome(0b1000_0000_0000_0001));
    try std.testing.expect(solution.isBitPalindrome(0b0110_0000_0000_0110));
    try std.testing.expect(!solution.isBitPalindrome(1));
    try std.testing.expect(!solution.isBitPalindrome(0x00FF));
}

test "reverseLowBits reverses only the requested bits" {
    try std.testing.expectEqual(@as(u32, 0b110), solution.reverseLowBits(0b011, 3));
    try std.testing.expectEqual(@as(u32, 0b001), solution.reverseLowBits(0b100, 3));
    try std.testing.expectEqual(@as(u32, 0b0001), solution.reverseLowBits(0xFFFF_FFF8, 4));
    try std.testing.expectEqual(@as(u32, 1), solution.reverseLowBits(1, 1));
    try std.testing.expectEqual(@as(u32, 0x8000_0000), solution.reverseLowBits(1, 32));
}

test "reverseLowBits with zero bits returns zero" {
    try std.testing.expectEqual(@as(u32, 0), solution.reverseLowBits(0xFFFF_FFFF, 0));
}

test "bitReversalPermute reorders eight items" {
    var items = [_]u32{ 0, 1, 2, 3, 4, 5, 6, 7 };
    try solution.bitReversalPermute(&items);
    try std.testing.expectEqualSlices(u32, &.{ 0, 4, 2, 6, 1, 5, 3, 7 }, &items);
}

test "bitReversalPermute is its own inverse" {
    var items: [64]u32 = undefined;
    for (&items, 0..) |*item, i| item.* = @intCast(i * 10);
    try solution.bitReversalPermute(&items);
    try std.testing.expectEqual(@as(u32, 320), items[1]);
    try std.testing.expectEqual(@as(u32, 10), items[32]);
    try solution.bitReversalPermute(&items);
    for (items, 0..) |item, i| try std.testing.expectEqual(@as(u32, @intCast(i * 10)), item);
}

test "bitReversalPermute keeps one and two items in place" {
    var one = [_]u32{9};
    try solution.bitReversalPermute(&one);
    try std.testing.expectEqualSlices(u32, &.{9}, &one);
    var two = [_]u32{ 1, 2 };
    try solution.bitReversalPermute(&two);
    try std.testing.expectEqualSlices(u32, &.{ 1, 2 }, &two);
}

test "bitReversalPermute rejects lengths that are not powers of two" {
    var three = [_]u32{ 1, 2, 3 };
    try std.testing.expectError(error.NotPowerOfTwo, solution.bitReversalPermute(&three));
    try std.testing.expectEqualSlices(u32, &.{ 1, 2, 3 }, &three);
    var empty = [_]u32{};
    try std.testing.expectError(error.NotPowerOfTwo, solution.bitReversalPermute(&empty));
}
