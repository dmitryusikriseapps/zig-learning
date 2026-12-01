const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

test "sum adds values through a callback" {
    try std.testing.expectEqual(@as(i64, 15), solution.sum(&.{ 1, 2, 3, 4, 5 }));
    try std.testing.expectEqual(@as(i64, 0), solution.sum(&.{}));
    const max = std.math.maxInt(c_int);
    try std.testing.expectEqual(@as(i64, 3 * @as(i64, max)), solution.sum(&.{ max, max, max }));
}

test "countAbove reads the threshold from the context" {
    const values = [_]c_int{ 5, -3, 12, 7, 0 };
    try std.testing.expectEqual(@as(usize, 3), solution.countAbove(&values, 0));
    try std.testing.expectEqual(@as(usize, 1), solution.countAbove(&values, 7));
    try std.testing.expectEqual(@as(usize, 0), solution.countAbove(&values, 100));
    try std.testing.expectEqual(@as(usize, 0), solution.countAbove(&.{}, 0));
}

test "countInRange reads both bounds from the context" {
    const values = [_]c_int{ 1, 5, 10, 15, 20 };
    try std.testing.expectEqual(@as(usize, 3), solution.countInRange(&values, 5, 15));
    try std.testing.expectEqual(@as(usize, 1), solution.countInRange(&values, 20, 20));
    try std.testing.expectEqual(@as(usize, 0), solution.countInRange(&values, 16, 19));
    try std.testing.expectEqual(@as(usize, 0), solution.countInRange(&values, 10, 5));
}

test "sortDescending sorts with a Zig comparison" {
    var values = [_]c_int{ 3, -1, 42, 7, 7, std.math.minInt(c_int), std.math.maxInt(c_int) };
    solution.sortDescending(&values);
    try std.testing.expectEqualSlices(c_int, &.{ std.math.maxInt(c_int), 42, 7, 7, 3, -1, std.math.minInt(c_int) }, &values);
}

test "sortDescending handles short slices" {
    var empty = [_]c_int{};
    solution.sortDescending(&empty);
    var one = [_]c_int{9};
    solution.sortDescending(&one);
    try std.testing.expectEqualSlices(c_int, &.{9}, &one);
}

test "collectEven collects in order" {
    const evens = try solution.collectEven(gpa, &.{ 1, 2, 3, 4, -6, 0, 7 });
    defer gpa.free(evens);
    try std.testing.expectEqualSlices(c_int, &.{ 2, 4, -6, 0 }, evens);
}

test "collectEven with no even values" {
    const evens = try solution.collectEven(gpa, &.{ 1, 3, 5 });
    defer gpa.free(evens);
    try std.testing.expectEqual(@as(usize, 0), evens.len);
}

fn collectEvenAndFree(allocator: std.mem.Allocator, values: []const c_int) !void {
    const evens = try solution.collectEven(allocator, values);
    allocator.free(evens);
}

test "collectEven reports allocation failure without leaking" {
    var values: [64]c_int = undefined;
    for (&values, 0..) |*value, i| value.* = @intCast(i * 2);
    try std.testing.expectError(error.OutOfMemory, solution.collectEven(std.testing.failing_allocator, &values));
    try std.testing.checkAllAllocationFailures(gpa, collectEvenAndFree, .{@as([]const c_int, &values)});
}
