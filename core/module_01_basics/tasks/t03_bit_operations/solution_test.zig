const std = @import("std");
const solution = @import("solution.zig");

test "setBit sets the requested bit" {
    try std.testing.expectEqual(@as(u32, 1), solution.setBit(0, 0));
    try std.testing.expectEqual(@as(u32, 0x8000_0000), solution.setBit(0, 31));
    try std.testing.expectEqual(@as(u32, 0b1110), solution.setBit(0b1010, 2));
}

test "setBit keeps an already set bit" {
    try std.testing.expectEqual(@as(u32, 0b1010), solution.setBit(0b1010, 1));
}

test "clearBit clears the requested bit" {
    try std.testing.expectEqual(@as(u32, 0x7FFF_FFFF), solution.clearBit(0xFFFF_FFFF, 31));
    try std.testing.expectEqual(@as(u32, 0b1000), solution.clearBit(0b1010, 1));
}

test "clearBit keeps an already cleared bit" {
    try std.testing.expectEqual(@as(u32, 0b100), solution.clearBit(0b100, 0));
}

test "toggleBit flips the requested bit" {
    try std.testing.expectEqual(@as(u32, 0b1011), solution.toggleBit(0b1010, 0));
    try std.testing.expectEqual(@as(u32, 0b1000), solution.toggleBit(0b1010, 1));
    try std.testing.expectEqual(@as(u32, 0), solution.toggleBit(0x8000_0000, 31));
}

test "isBitSet reports single bits" {
    try std.testing.expect(solution.isBitSet(0b1010, 1));
    try std.testing.expect(!solution.isBitSet(0b1010, 0));
    try std.testing.expect(solution.isBitSet(0x8000_0000, 31));
    try std.testing.expect(!solution.isBitSet(0, 31));
}

test "countOnes counts set bits" {
    try std.testing.expectEqual(@as(u6, 0), solution.countOnes(0));
    try std.testing.expectEqual(@as(u6, 3), solution.countOnes(0b1011));
    try std.testing.expectEqual(@as(u6, 32), solution.countOnes(0xFFFF_FFFF));
}

test "lowestSetBit finds the lowest set bit" {
    try std.testing.expectEqual(@as(u6, 0), solution.lowestSetBit(1));
    try std.testing.expectEqual(@as(u6, 3), solution.lowestSetBit(0b1000));
    try std.testing.expectEqual(@as(u6, 1), solution.lowestSetBit(0b1110));
    try std.testing.expectEqual(@as(u6, 31), solution.lowestSetBit(0x8000_0000));
}

test "lowestSetBit returns 32 for zero" {
    try std.testing.expectEqual(@as(u6, 32), solution.lowestSetBit(0));
}

test "bitWidth counts significant bits" {
    try std.testing.expectEqual(@as(u6, 0), solution.bitWidth(0));
    try std.testing.expectEqual(@as(u6, 1), solution.bitWidth(1));
    try std.testing.expectEqual(@as(u6, 8), solution.bitWidth(255));
    try std.testing.expectEqual(@as(u6, 9), solution.bitWidth(256));
    try std.testing.expectEqual(@as(u6, 32), solution.bitWidth(0xFFFF_FFFF));
}

test "swapHalves swaps 16-bit halves" {
    try std.testing.expectEqual(@as(u32, 0xABCD_1234), solution.swapHalves(0x1234_ABCD));
    try std.testing.expectEqual(@as(u32, 0x0000_FFFF), solution.swapHalves(0xFFFF_0000));
    try std.testing.expectEqual(@as(u32, 0), solution.swapHalves(0));
}
