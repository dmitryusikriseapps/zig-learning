const std = @import("std");
const solution = @import("solution.zig");

test "raiseVolume adds within range" {
    try std.testing.expectEqual(@as(u7, 120), solution.raiseVolume(100, 20));
    try std.testing.expectEqual(@as(u7, 127), solution.raiseVolume(100, 27));
}

test "raiseVolume clamps to 127" {
    try std.testing.expectEqual(@as(u7, 127), solution.raiseVolume(120, 100));
    try std.testing.expectEqual(@as(u7, 127), solution.raiseVolume(127, 127));
}

test "lowerVolume subtracts within range" {
    try std.testing.expectEqual(@as(u7, 7), solution.lowerVolume(10, 3));
    try std.testing.expectEqual(@as(u7, 0), solution.lowerVolume(10, 10));
}

test "lowerVolume clamps to 0" {
    try std.testing.expectEqual(@as(u7, 0), solution.lowerVolume(3, 10));
    try std.testing.expectEqual(@as(u7, 0), solution.lowerVolume(0, 127));
}

test "amplify multiplies within range" {
    try std.testing.expectEqual(@as(i16, 10_000), solution.amplify(1000, 10));
    try std.testing.expectEqual(@as(i16, -10_000), solution.amplify(-1000, 10));
    try std.testing.expectEqual(@as(i16, 0), solution.amplify(0, 32_767));
}

test "amplify clamps to the i16 range" {
    try std.testing.expectEqual(@as(i16, 32_767), solution.amplify(1000, 100));
    try std.testing.expectEqual(@as(i16, -32_768), solution.amplify(-1000, 100));
    try std.testing.expectEqual(@as(i16, 32_767), solution.amplify(-300, -200));
    try std.testing.expectEqual(@as(i16, 32_767), solution.amplify(-32_768, -1));
}

test "shiftLeftSaturating shifts within range" {
    try std.testing.expectEqual(@as(u16, 32_768), solution.shiftLeftSaturating(1, 15));
    try std.testing.expectEqual(@as(u16, 0xFF00), solution.shiftLeftSaturating(0x00FF, 8));
    try std.testing.expectEqual(@as(u16, 0), solution.shiftLeftSaturating(0, 15));
    try std.testing.expectEqual(@as(u16, 5), solution.shiftLeftSaturating(5, 0));
}

test "shiftLeftSaturating clamps to 65535" {
    try std.testing.expectEqual(@as(u16, 65_535), solution.shiftLeftSaturating(3, 15));
    try std.testing.expectEqual(@as(u16, 65_535), solution.shiftLeftSaturating(0x01FF, 8));
}

test "withdraw subtracts within range" {
    try std.testing.expectEqual(@as(i32, 70), solution.withdraw(100, 30));
    try std.testing.expectEqual(@as(i32, -30), solution.withdraw(0, 30));
    try std.testing.expectEqual(@as(i32, 130), solution.withdraw(100, -30));
}

test "withdraw clamps to the i32 range" {
    try std.testing.expectEqual(@as(i32, -2_147_483_648), solution.withdraw(-2_147_483_643, 10));
    try std.testing.expectEqual(@as(i32, 2_147_483_647), solution.withdraw(0, -2_147_483_648));
    try std.testing.expectEqual(@as(i32, 2_147_483_647), solution.withdraw(2_147_483_647, -1));
}
