const std = @import("std");
const solution = @import("solution.zig");

test "indexOf finds the first occurrence" {
    try std.testing.expectEqual(@as(?usize, 0), solution.indexOf("banana", 'b'));
    try std.testing.expectEqual(@as(?usize, 1), solution.indexOf("banana", 'a'));
    try std.testing.expectEqual(@as(?usize, 2), solution.indexOf("banana", 'n'));
}

test "indexOf returns null when absent" {
    try std.testing.expectEqual(@as(?usize, null), solution.indexOf("banana", 'x'));
    try std.testing.expectEqual(@as(?usize, null), solution.indexOf("", 'a'));
}

test "lastIndexOf finds the last occurrence" {
    try std.testing.expectEqual(@as(?usize, 5), solution.lastIndexOf("banana", 'a'));
    try std.testing.expectEqual(@as(?usize, 0), solution.lastIndexOf("banana", 'b'));
    try std.testing.expectEqual(@as(?usize, 0), solution.lastIndexOf("z", 'z'));
}

test "lastIndexOf returns null when absent" {
    try std.testing.expectEqual(@as(?usize, null), solution.lastIndexOf("banana", 'x'));
    try std.testing.expectEqual(@as(?usize, null), solution.lastIndexOf("", 'a'));
}

test "maxValue returns the largest element" {
    try std.testing.expectEqual(@as(?i32, 9), solution.maxValue(&.{ 3, 9, -2, 9, 4 }));
    try std.testing.expectEqual(@as(?i32, -2), solution.maxValue(&.{ -7, -2, -5 }));
    try std.testing.expectEqual(@as(?i32, -2_147_483_648), solution.maxValue(&.{-2_147_483_648}));
}

test "maxValue returns null for an empty list" {
    try std.testing.expectEqual(@as(?i32, null), solution.maxValue(&.{}));
}

test "indexOrEnd returns the index when present" {
    try std.testing.expectEqual(@as(usize, 2), solution.indexOrEnd("key=value", 'y'));
    try std.testing.expectEqual(@as(usize, 3), solution.indexOrEnd("key=value", '='));
}

test "indexOrEnd returns the length when absent" {
    try std.testing.expectEqual(@as(usize, 9), solution.indexOrEnd("key=value", '#'));
    try std.testing.expectEqual(@as(usize, 0), solution.indexOrEnd("", '#'));
}

test "indexOfPresent returns the index" {
    try std.testing.expectEqual(@as(usize, 3), solution.indexOfPresent("key=value", '='));
    try std.testing.expectEqual(@as(usize, 0), solution.indexOfPresent("=", '='));
}

test "cappedMax without a cap" {
    try std.testing.expectEqual(@as(?i32, 9), solution.cappedMax(&.{ 3, 9, 4 }, null));
}

test "cappedMax limits the result to the cap" {
    try std.testing.expectEqual(@as(?i32, 5), solution.cappedMax(&.{ 3, 9, 4 }, 5));
    try std.testing.expectEqual(@as(?i32, 9), solution.cappedMax(&.{ 3, 9, 4 }, 9));
    try std.testing.expectEqual(@as(?i32, 4), solution.cappedMax(&.{ 3, 4 }, 100));
    try std.testing.expectEqual(@as(?i32, -10), solution.cappedMax(&.{ 3, 4 }, -10));
}

test "cappedMax returns null for an empty list" {
    try std.testing.expectEqual(@as(?i32, null), solution.cappedMax(&.{}, 5));
    try std.testing.expectEqual(@as(?i32, null), solution.cappedMax(&.{}, null));
}
