const std = @import("std");
const solution = @import("solution.zig");

const words = [_]u64{
    0b1011, // positions 0, 1, 3
    0,
    1 << 63, // position 191
    0x8000_0000_0000_0001, // positions 192, 255
};

test "count adds the set bits of every word" {
    try std.testing.expectEqual(@as(usize, 6), solution.count(&words));
    try std.testing.expectEqual(@as(usize, 0), solution.count(&.{}));
    try std.testing.expectEqual(@as(usize, 128), solution.count(&.{ ~@as(u64, 0), ~@as(u64, 0) }));
}

test "rank counts set bits below an index" {
    try std.testing.expectEqual(@as(usize, 0), solution.rank(&words, 0));
    try std.testing.expectEqual(@as(usize, 1), solution.rank(&words, 1));
    try std.testing.expectEqual(@as(usize, 2), solution.rank(&words, 3));
    try std.testing.expectEqual(@as(usize, 3), solution.rank(&words, 4));
    try std.testing.expectEqual(@as(usize, 3), solution.rank(&words, 64));
    try std.testing.expectEqual(@as(usize, 3), solution.rank(&words, 191));
    try std.testing.expectEqual(@as(usize, 4), solution.rank(&words, 192));
    try std.testing.expectEqual(@as(usize, 5), solution.rank(&words, 255));
    try std.testing.expectEqual(@as(usize, 6), solution.rank(&words, 256));
}

test "firstSet finds the next set position" {
    try std.testing.expectEqual(@as(?usize, 0), solution.firstSet(&words, 0));
    try std.testing.expectEqual(@as(?usize, 3), solution.firstSet(&words, 2));
    try std.testing.expectEqual(@as(?usize, 191), solution.firstSet(&words, 4));
    try std.testing.expectEqual(@as(?usize, 192), solution.firstSet(&words, 192));
    try std.testing.expectEqual(@as(?usize, 255), solution.firstSet(&words, 193));
}

test "firstSet returns null past the last set position" {
    try std.testing.expectEqual(@as(?usize, null), solution.firstSet(&words, 256));
    try std.testing.expectEqual(@as(?usize, null), solution.firstSet(&words, 1000));
    try std.testing.expectEqual(@as(?usize, null), solution.firstSet(&.{ 1, 0 }, 1));
    try std.testing.expectEqual(@as(?usize, null), solution.firstSet(&.{}, 0));
}

test "firstUnset finds the next clear position" {
    try std.testing.expectEqual(@as(?usize, 2), solution.firstUnset(&words, 0));
    try std.testing.expectEqual(@as(?usize, 4), solution.firstUnset(&words, 3));
    try std.testing.expectEqual(@as(?usize, 193), solution.firstUnset(&words, 192));
    const full = [_]u64{ ~@as(u64, 0), ~@as(u64, 0) ^ (1 << 10) };
    try std.testing.expectEqual(@as(?usize, 74), solution.firstUnset(&full, 0));
    try std.testing.expectEqual(@as(?usize, null), solution.firstUnset(&full, 75));
    try std.testing.expectEqual(@as(?usize, null), solution.firstUnset(&.{~@as(u64, 0)}, 0));
    try std.testing.expectEqual(@as(?usize, null), solution.firstUnset(&words, 256));
}

test "lastSet finds the highest set position" {
    try std.testing.expectEqual(@as(?usize, 255), solution.lastSet(&words));
    try std.testing.expectEqual(@as(?usize, 3), solution.lastSet(words[0..2]));
    try std.testing.expectEqual(@as(?usize, 64), solution.lastSet(&.{ 0, 1, 0 }));
    try std.testing.expectEqual(@as(?usize, null), solution.lastSet(&.{ 0, 0 }));
    try std.testing.expectEqual(@as(?usize, null), solution.lastSet(&.{}));
}

test "select finds the set bit with a given rank" {
    try std.testing.expectEqual(@as(?usize, 0), solution.select(&words, 0));
    try std.testing.expectEqual(@as(?usize, 1), solution.select(&words, 1));
    try std.testing.expectEqual(@as(?usize, 3), solution.select(&words, 2));
    try std.testing.expectEqual(@as(?usize, 191), solution.select(&words, 3));
    try std.testing.expectEqual(@as(?usize, 192), solution.select(&words, 4));
    try std.testing.expectEqual(@as(?usize, 255), solution.select(&words, 5));
    try std.testing.expectEqual(@as(?usize, null), solution.select(&words, 6));
    try std.testing.expectEqual(@as(?usize, null), solution.select(&.{}, 0));
}

test "select and rank are inverse" {
    for (0..6) |n| {
        const position = solution.select(&words, n).?;
        try std.testing.expectEqual(n, solution.rank(&words, position));
    }
}

test "collect lists set positions in order" {
    var buffer: [8]usize = undefined;
    try std.testing.expectEqualSlices(usize, &.{ 0, 1, 3, 191, 192, 255 }, solution.collect(&words, &buffer));
    try std.testing.expectEqualSlices(usize, &.{}, solution.collect(&.{ 0, 0 }, &buffer));
    var full: [64]usize = undefined;
    const all = solution.collect(&.{~@as(u64, 0)}, &full);
    try std.testing.expectEqual(@as(usize, 64), all.len);
    for (all, 0..) |position, i| try std.testing.expectEqual(i, position);
}
