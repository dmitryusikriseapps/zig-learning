const std = @import("std");
const solution = @import("solution.zig");

const items = [_]i32{ 1, 3, -2, 5, 4 };

test "firstN returns a prefix" {
    try std.testing.expectEqualSlices(i32, &.{ 1, 3 }, solution.firstN(&items, 2));
    try std.testing.expectEqualSlices(i32, &.{}, solution.firstN(&items, 0));
}

test "firstN returns everything when n is too large" {
    try std.testing.expectEqualSlices(i32, &items, solution.firstN(&items, 99));
}

test "firstN points into the input" {
    try std.testing.expectEqual(@as([*]const i32, &items), solution.firstN(&items, 3).ptr);
}

test "lastN returns a suffix" {
    try std.testing.expectEqualSlices(i32, &.{ 5, 4 }, solution.lastN(&items, 2));
    try std.testing.expectEqualSlices(i32, &.{}, solution.lastN(&items, 0));
}

test "lastN returns everything when n is too large" {
    try std.testing.expectEqualSlices(i32, &items, solution.lastN(&items, 5));
    try std.testing.expectEqualSlices(i32, &items, solution.lastN(&items, 6));
}

test "windowSums sums each window" {
    var out: [5]i32 = undefined;
    try std.testing.expectEqualSlices(i32, &.{ 4, 1, 3, 9 }, solution.windowSums(&items, 2, &out));
    try std.testing.expectEqualSlices(i32, &.{ 2, 6, 7 }, solution.windowSums(&items, 3, &out));
}

test "windowSums with width 1 copies the items" {
    var out: [5]i32 = undefined;
    try std.testing.expectEqualSlices(i32, &items, solution.windowSums(&items, 1, &out));
}

test "windowSums with full width returns one sum" {
    var out: [1]i32 = undefined;
    try std.testing.expectEqualSlices(i32, &.{11}, solution.windowSums(&items, 5, &out));
}

test "windowSums returns empty when the window is too wide" {
    var out: [1]i32 = undefined;
    try std.testing.expectEqual(@as(usize, 0), solution.windowSums(&items, 6, &out).len);
    try std.testing.expectEqual(@as(usize, 0), solution.windowSums(&.{}, 1, &out).len);
}

test "maxWindowStart finds the largest window" {
    try std.testing.expectEqual(@as(usize, 3), solution.maxWindowStart(&items, 2));
    try std.testing.expectEqual(@as(usize, 2), solution.maxWindowStart(&items, 3));
    try std.testing.expectEqual(@as(usize, 0), solution.maxWindowStart(&items, 5));
}

test "maxWindowStart prefers the first of equal windows" {
    try std.testing.expectEqual(@as(usize, 0), solution.maxWindowStart(&.{ 2, 2, 2, 2 }, 2));
    try std.testing.expectEqual(@as(usize, 1), solution.maxWindowStart(&.{ -5, -1, -3, -1 }, 1));
}

test "rotateLeft rotates in place" {
    var values = [_]i32{ 1, 2, 3, 4, 5 };
    solution.rotateLeft(&values, 2);
    try std.testing.expectEqualSlices(i32, &.{ 3, 4, 5, 1, 2 }, &values);
}

test "rotateLeft by zero or the length keeps the order" {
    var values = [_]i32{ 1, 2, 3 };
    solution.rotateLeft(&values, 0);
    try std.testing.expectEqualSlices(i32, &.{ 1, 2, 3 }, &values);
    solution.rotateLeft(&values, 3);
    try std.testing.expectEqualSlices(i32, &.{ 1, 2, 3 }, &values);
}

test "rotateLeft wraps large amounts" {
    var values = [_]i32{ 1, 2, 3, 4 };
    solution.rotateLeft(&values, 9);
    try std.testing.expectEqualSlices(i32, &.{ 2, 3, 4, 1 }, &values);
}

test "rotateLeft accepts an empty slice" {
    var values = [_]i32{};
    solution.rotateLeft(&values, 3);
    try std.testing.expectEqual(@as(usize, 0), values.len);
}
