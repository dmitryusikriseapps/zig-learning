const std = @import("std");
const solution = @import("solution.zig");

test "dotProduct multiplies pairwise" {
    try std.testing.expectEqual(@as(i64, 32), solution.dotProduct(&.{ 1, 2, 3 }, &.{ 4, 5, 6 }));
    try std.testing.expectEqual(@as(i64, -11), solution.dotProduct(&.{ -2, 3 }, &.{ 4, -1 }));
}

test "dotProduct of empty inputs" {
    try std.testing.expectEqual(@as(i64, 0), solution.dotProduct(&.{}, &.{}));
}

test "dotProduct does not overflow i32" {
    const max: i32 = 2_147_483_647;
    try std.testing.expectEqual(@as(i64, 9_223_372_028_264_841_218), solution.dotProduct(&.{ max, max }, &.{ max, max }));
}

test "hammingDistance counts differing positions" {
    try std.testing.expectEqual(@as(usize, 3), solution.hammingDistance("karolin", "kathrin"));
    try std.testing.expectEqual(@as(usize, 3), solution.hammingDistance("abc", "xyz"));
}

test "hammingDistance of equal and empty inputs" {
    try std.testing.expectEqual(@as(usize, 0), solution.hammingDistance("abc", "abc"));
    try std.testing.expectEqual(@as(usize, 0), solution.hammingDistance("", ""));
}

test "weightedSum weights by position" {
    try std.testing.expectEqual(@as(u64, 5), solution.weightedSum(&.{5}));
    try std.testing.expectEqual(@as(u64, 14), solution.weightedSum(&.{ 1, 2, 3 }));
    try std.testing.expectEqual(@as(u64, 10), solution.weightedSum(&.{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 1 }));
}

test "weightedSum of an empty input" {
    try std.testing.expectEqual(@as(u64, 0), solution.weightedSum(&.{}));
}

test "weightedSum exceeds u32" {
    try std.testing.expectEqual(@as(u64, 12_884_901_885), solution.weightedSum(&.{ 0xFFFF_FFFF, 0xFFFF_FFFF }));
}

test "indexOfMax finds the largest value" {
    try std.testing.expectEqual(@as(usize, 0), solution.indexOfMax(&.{-5}));
    try std.testing.expectEqual(@as(usize, 1), solution.indexOfMax(&.{ -3, -1, -2 }));
    try std.testing.expectEqual(@as(usize, 3), solution.indexOfMax(&.{ 1, 2, 3, 4 }));
}

test "indexOfMax returns the first of equal maxima" {
    try std.testing.expectEqual(@as(usize, 1), solution.indexOfMax(&.{ 3, 9, 2, 9 }));
    try std.testing.expectEqual(@as(usize, 0), solution.indexOfMax(&.{ 7, 7, 7 }));
}

test "countIncreases counts strict increases" {
    try std.testing.expectEqual(@as(usize, 2), solution.countIncreases(&.{ 1, 2, 2, 3, 1 }));
    try std.testing.expectEqual(@as(usize, 0), solution.countIncreases(&.{ 5, 4, 3 }));
    try std.testing.expectEqual(@as(usize, 3), solution.countIncreases(&.{ -3, -2, -1, 0 }));
}

test "countIncreases of short inputs" {
    try std.testing.expectEqual(@as(usize, 0), solution.countIncreases(&.{}));
    try std.testing.expectEqual(@as(usize, 0), solution.countIncreases(&.{1}));
}
