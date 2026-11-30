const std = @import("std");
const solution = @import("solution.zig");

test "countPrimesBelow small limits" {
    try std.testing.expectEqual(@as(u32, 0), solution.countPrimesBelow(0));
    try std.testing.expectEqual(@as(u32, 0), solution.countPrimesBelow(2));
    try std.testing.expectEqual(@as(u32, 1), solution.countPrimesBelow(3));
    try std.testing.expectEqual(@as(u32, 4), solution.countPrimesBelow(10));
    try std.testing.expectEqual(@as(u32, 4), solution.countPrimesBelow(11));
}

test "countPrimesBelow larger limits" {
    try std.testing.expectEqual(@as(u32, 25), solution.countPrimesBelow(100));
    try std.testing.expectEqual(@as(u32, 168), solution.countPrimesBelow(1000));
}

test "firstPairStart finds the first pair" {
    try std.testing.expectEqual(@as(usize, 0), solution.firstPairStart(&.{ 1, 4, 6, 3 }, 7));
    try std.testing.expectEqual(@as(usize, 2), solution.firstPairStart(&.{ 1, 4, 6, 3 }, 9));
    try std.testing.expectEqual(@as(usize, 0), solution.firstPairStart(&.{ 5, 5 }, 10));
    try std.testing.expectEqual(@as(usize, 1), solution.firstPairStart(&.{ 9, -2, 0, 2 }, 0));
}

test "firstPairStart returns len when no pair exists" {
    try std.testing.expectEqual(@as(usize, 0), solution.firstPairStart(&.{}, 0));
    try std.testing.expectEqual(@as(usize, 1), solution.firstPairStart(&.{5}, 10));
    try std.testing.expectEqual(@as(usize, 2), solution.firstPairStart(&.{ 1, 2 }, 10));
}

test "firstPairStart does not wrap on overflow" {
    const max: i32 = 2_147_483_647;
    try std.testing.expectEqual(@as(usize, 2), solution.firstPairStart(&.{ max, max }, -2));
    try std.testing.expectEqual(@as(usize, 0), solution.firstPairStart(&.{ -2_147_483_648, max }, -1));
}

test "countRowsWithoutZero skips rows containing zero" {
    const rows = [_][]const i32{ &.{ 1, 2 }, &.{ 0, 3 }, &.{}, &.{ 4, 0, 5 }, &.{6} };
    try std.testing.expectEqual(@as(usize, 3), solution.countRowsWithoutZero(&rows));
}

test "countRowsWithoutZero with all or no matching rows" {
    const zeros = [_][]const i32{ &.{0}, &.{ 1, 0 } };
    const none = [_][]const i32{ &.{ 1, 2, 3 }, &.{-1} };
    try std.testing.expectEqual(@as(usize, 0), solution.countRowsWithoutZero(&zeros));
    try std.testing.expectEqual(@as(usize, 2), solution.countRowsWithoutZero(&none));
    try std.testing.expectEqual(@as(usize, 0), solution.countRowsWithoutZero(&.{}));
}
