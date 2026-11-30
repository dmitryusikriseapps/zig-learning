const std = @import("std");
const solution = @import("solution.zig");

test "swap reverses the pair" {
    const first, const second = solution.swap(.{ 1, 2 });
    try std.testing.expectEqual(@as(u8, 2), first);
    try std.testing.expectEqual(@as(u8, 1), second);
}

test "swap keeps equal elements" {
    const pair = solution.swap(.{ 7, 7 });
    try std.testing.expectEqual(@as(u8, 7), pair[0]);
    try std.testing.expectEqual(@as(u8, 7), pair[1]);
}

test "sortPair orders ascending" {
    const low, const high = solution.sortPair(9, -3);
    try std.testing.expectEqual(@as(i32, -3), low);
    try std.testing.expectEqual(@as(i32, 9), high);
}

test "sortPair keeps an ordered pair" {
    const low, const high = solution.sortPair(-2_147_483_648, 2_147_483_647);
    try std.testing.expectEqual(@as(i32, -2_147_483_648), low);
    try std.testing.expectEqual(@as(i32, 2_147_483_647), high);
}

test "splitDuration splits seconds" {
    const hours, const minutes, const seconds = solution.splitDuration(3_725);
    try std.testing.expectEqual(@as(u32, 1), hours);
    try std.testing.expectEqual(@as(u6, 2), minutes);
    try std.testing.expectEqual(@as(u6, 5), seconds);
}

test "splitDuration handles zero and the largest input" {
    const zero = solution.splitDuration(0);
    try std.testing.expectEqual(@as(u32, 0), zero[0]);
    try std.testing.expectEqual(@as(u6, 0), zero[1]);
    try std.testing.expectEqual(@as(u6, 0), zero[2]);

    const hours, const minutes, const seconds = solution.splitDuration(0xFFFF_FFFF);
    try std.testing.expectEqual(@as(u32, 1_193_046), hours);
    try std.testing.expectEqual(@as(u6, 28), minutes);
    try std.testing.expectEqual(@as(u6, 15), seconds);
}

test "joinDuration sums the parts" {
    try std.testing.expectEqual(@as(u64, 3_725), solution.joinDuration(.{ 1, 2, 5 }));
    try std.testing.expectEqual(@as(u64, 59), solution.joinDuration(.{ 0, 0, 59 }));
}

test "joinDuration does not overflow" {
    try std.testing.expectEqual(@as(u64, 15_461_882_265_599), solution.joinDuration(.{ 0xFFFF_FFFF, 59, 59 }));
}

test "joinDuration inverts splitDuration" {
    try std.testing.expectEqual(@as(u64, 98_765), solution.joinDuration(solution.splitDuration(98_765)));
}

test "minMax finds the extremes" {
    const low, const high = try solution.minMax(&.{ 4, -7, 12, 0, 12 });
    try std.testing.expectEqual(@as(i32, -7), low);
    try std.testing.expectEqual(@as(i32, 12), high);
}

test "minMax of one element" {
    const low, const high = try solution.minMax(&.{42});
    try std.testing.expectEqual(@as(i32, 42), low);
    try std.testing.expectEqual(@as(i32, 42), high);
}

test "minMax rejects an empty slice" {
    try std.testing.expectError(error.Empty, solution.minMax(&.{}));
}
