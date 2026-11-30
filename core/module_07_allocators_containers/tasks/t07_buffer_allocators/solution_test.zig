const std = @import("std");
const solution = @import("solution.zig");

const Part = []const u8;

fn expectParts(expected: []const Part, actual: []const Part) !void {
    try std.testing.expectEqual(expected.len, actual.len);
    for (expected, actual) |want, got| try std.testing.expectEqualStrings(want, got);
}

test "splitIntoBuffer splits on the delimiter" {
    var buffer: [256]u8 align(@alignOf(Part)) = undefined;
    const parts = try solution.splitIntoBuffer(&buffer, "a,bc,,d", ',');
    try expectParts(&.{ "a", "bc", "", "d" }, parts);
}

test "splitIntoBuffer allocates the result inside the buffer" {
    var buffer: [256]u8 align(@alignOf(Part)) = undefined;
    const parts = try solution.splitIntoBuffer(&buffer, "x y", ' ');
    const start = @intFromPtr(&buffer);
    try std.testing.expect(@intFromPtr(parts.ptr) >= start and @intFromPtr(parts.ptr) < start + buffer.len);
}

test "splitIntoBuffer of empty text gives one empty part" {
    var buffer: [64]u8 align(@alignOf(Part)) = undefined;
    const parts = try solution.splitIntoBuffer(&buffer, "", ',');
    try expectParts(&.{""}, parts);
}

test "splitIntoBuffer fits a buffer of exactly the needed size" {
    var buffer: [3 * @sizeOf(Part)]u8 align(@alignOf(Part)) = undefined;
    const parts = try solution.splitIntoBuffer(&buffer, "1;2;3", ';');
    try expectParts(&.{ "1", "2", "3" }, parts);
}

test "splitIntoBuffer reports a buffer that is too small" {
    var buffer: [2 * @sizeOf(Part)]u8 align(@alignOf(Part)) = undefined;
    try std.testing.expectError(error.OutOfMemory, solution.splitIntoBuffer(&buffer, "1;2;3", ';'));
}

test "countAllocations divides the buffer" {
    var buffer: [100]u8 = undefined;
    try std.testing.expectEqual(@as(usize, 10), solution.countAllocations(&buffer, 10));
    try std.testing.expectEqual(@as(usize, 3), solution.countAllocations(&buffer, 30));
    try std.testing.expectEqual(@as(usize, 100), solution.countAllocations(&buffer, 1));
}

test "countAllocations of an oversized item is zero" {
    var buffer: [16]u8 = undefined;
    try std.testing.expectEqual(@as(usize, 0), solution.countAllocations(&buffer, 17));
}

test "countAllocations of an empty buffer is zero" {
    try std.testing.expectEqual(@as(usize, 0), solution.countAllocations(&.{}, 1));
}

test "countDistinct counts unique values" {
    var scratch: [4096]u8 = undefined;
    try std.testing.expectEqual(@as(usize, 3), try solution.countDistinct(&scratch, std.testing.allocator, &.{ 4, 1, 4, 9, 1 }));
}

test "countDistinct of no values is zero" {
    var scratch: [16]u8 = undefined;
    try std.testing.expectEqual(@as(usize, 0), try solution.countDistinct(&scratch, std.testing.allocator, &.{}));
}

test "countDistinct uses the scratch buffer first" {
    var scratch: [4096]u8 = undefined;
    try std.testing.expectEqual(@as(usize, 2), try solution.countDistinct(&scratch, std.testing.failing_allocator, &.{ 7, 8, 7 }));
}

test "countDistinct falls back when the scratch buffer is too small" {
    var scratch: [32]u8 = undefined;
    var values: [1000]u32 = undefined;
    for (&values, 0..) |*value, i| value.* = @intCast(i % 600);
    try std.testing.expectEqual(@as(usize, 600), try solution.countDistinct(&scratch, std.testing.allocator, &values));
}

test "countDistinct reports exhausted scratch and fallback" {
    try std.testing.expectError(error.OutOfMemory, solution.countDistinct(&.{}, std.testing.failing_allocator, &.{1}));
}
