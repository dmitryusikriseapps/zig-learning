const std = @import("std");
const solution = @import("solution.zig");

fn sequenceI32(comptime n: usize) [n]i32 {
    var out: [n]i32 = undefined;
    for (&out, 0..) |*value, i| value.* = @as(i32, @intCast(i)) - 10;
    return out;
}

test "sum handles empty, short and exact-lane inputs" {
    try std.testing.expectEqual(8, solution.lanes);
    try std.testing.expectEqual(@as(i64, 0), solution.sum(&.{}));
    try std.testing.expectEqual(@as(i64, 6), solution.sum(&.{ 1, 2, 3 }));
    try std.testing.expectEqual(@as(i64, 36), solution.sum(&.{ 1, 2, 3, 4, 5, 6, 7, 8 }));
}

test "sum adds the tail after full vectors" {
    const values = sequenceI32(21);
    try std.testing.expectEqual(@as(i64, 0), solution.sum(&values));
    try std.testing.expectEqual(@as(i64, -55), solution.sum(values[0..10]));
}

test "sum does not overflow i32" {
    const big: [19]i32 = @splat(std.math.maxInt(i32));
    try std.testing.expectEqual(@as(i64, 19) * std.math.maxInt(i32), solution.sum(&big));
    const small: [9]i32 = @splat(std.math.minInt(i32));
    try std.testing.expectEqual(@as(i64, 9) * std.math.minInt(i32), solution.sum(&small));
}

test "dot multiplies and adds pairs" {
    try std.testing.expectEqual(@as(f32, 0), try solution.dot(&.{}, &.{}));
    try std.testing.expectEqual(@as(f32, 32), try solution.dot(&.{ 1, 2, 3 }, &.{ 4, 5, 6 }));
    var a: [19]f32 = undefined;
    var b: [19]f32 = undefined;
    for (&a, &b, 0..) |*x, *y, i| {
        x.* = @floatFromInt(i);
        y.* = 2;
    }
    try std.testing.expectEqual(@as(f32, 342), try solution.dot(&a, &b));
}

test "dot rejects slices of different lengths" {
    try std.testing.expectError(error.LengthMismatch, solution.dot(&.{ 1, 2 }, &.{1}));
    try std.testing.expectError(error.LengthMismatch, solution.dot(&.{}, &.{1}));
}

test "scale multiplies every element in place" {
    var values: [11]f32 = undefined;
    for (&values, 0..) |*value, i| value.* = @floatFromInt(i);
    solution.scale(&values, -0.5);
    for (values, 0..) |value, i| try std.testing.expectEqual(@as(f32, @floatFromInt(i)) * -0.5, value);
    var empty = [_]f32{};
    solution.scale(&empty, 3);
}

test "maxValue finds the largest element" {
    try std.testing.expectEqual(@as(?i32, null), solution.maxValue(&.{}));
    try std.testing.expectEqual(@as(?i32, -7), solution.maxValue(&.{-7}));
    try std.testing.expectEqual(@as(?i32, 9), solution.maxValue(&.{ 3, 9, -1 }));
    try std.testing.expectEqual(@as(?i32, -1), solution.maxValue(&.{ -8, -7, -6, -5, -4, -3, -2, -1 }));
}

test "maxValue finds a maximum in the vector part or the tail" {
    var values = sequenceI32(20);
    try std.testing.expectEqual(@as(?i32, 9), solution.maxValue(&values));
    values[3] = 1000;
    try std.testing.expectEqual(@as(?i32, 1000), solution.maxValue(&values));
    values[19] = 2000;
    try std.testing.expectEqual(@as(?i32, 2000), solution.maxValue(&values));
    const lowest: [17]i32 = @splat(std.math.minInt(i32));
    try std.testing.expectEqual(@as(?i32, std.math.minInt(i32)), solution.maxValue(&lowest));
}

test "countEqual counts matching bytes" {
    try std.testing.expectEqual(@as(usize, 0), solution.countEqual("", 'a'));
    try std.testing.expectEqual(@as(usize, 2), solution.countEqual("banana", 'n'));
    try std.testing.expectEqual(@as(usize, 0), solution.countEqual("banana", 'x'));
    const text = "the quick brown fox jumps over the lazy dog, then the end";
    try std.testing.expectEqual(@as(usize, 11), solution.countEqual(text, ' '));
    try std.testing.expectEqual(@as(usize, 6), solution.countEqual(text, 'e'));
}

test "countEqual counts full vectors of matches" {
    const zeros: [48]u8 = @splat(0);
    try std.testing.expectEqual(@as(usize, 48), solution.countEqual(&zeros, 0));
    try std.testing.expectEqual(@as(usize, 0), solution.countEqual(&zeros, 255));
}

test "allBelow checks every element" {
    try std.testing.expect(solution.allBelow(&.{}, 0));
    try std.testing.expect(solution.allBelow(&.{ 1, 2, 3 }, 4));
    try std.testing.expect(!solution.allBelow(&.{ 1, 2, 4 }, 4));
    var values: [25]u32 = @splat(10);
    try std.testing.expect(solution.allBelow(&values, 11));
    values[5] = 11;
    try std.testing.expect(!solution.allBelow(&values, 11));
    values[5] = 0;
    values[24] = 99;
    try std.testing.expect(!solution.allBelow(&values, 11));
}
