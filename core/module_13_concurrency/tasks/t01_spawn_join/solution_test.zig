const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

fn expectChunk(start: usize, end: usize, got: solution.Chunk) !void {
    try std.testing.expectEqual(start, got.start);
    try std.testing.expectEqual(end, got.end);
}

test "chunk splits a range evenly" {
    try expectChunk(0, 2, solution.chunk(10, 4, 0));
    try expectChunk(2, 5, solution.chunk(10, 4, 1));
    try expectChunk(5, 7, solution.chunk(10, 4, 2));
    try expectChunk(7, 10, solution.chunk(10, 4, 3));
}

test "chunk handles more threads than items" {
    try expectChunk(0, 0, solution.chunk(2, 4, 0));
    try expectChunk(0, 1, solution.chunk(2, 4, 1));
    try expectChunk(1, 1, solution.chunk(2, 4, 2));
    try expectChunk(1, 2, solution.chunk(2, 4, 3));
    try expectChunk(0, 0, solution.chunk(0, 3, 2));
    try expectChunk(0, 7, solution.chunk(7, 1, 0));
}

test "parallelSum matches a sequential sum" {
    const values = try gpa.alloc(u64, 1000);
    defer gpa.free(values);
    for (values, 1..) |*value, i| value.* = i;
    for (1..solution.max_threads + 1) |thread_count| {
        try std.testing.expectEqual(@as(u64, 500500), try solution.parallelSum(values, thread_count));
    }
}

test "parallelSum handles empty and tiny inputs" {
    try std.testing.expectEqual(@as(u64, 0), try solution.parallelSum(&.{}, 3));
    try std.testing.expectEqual(@as(u64, 42), try solution.parallelSum(&.{42}, 8));
    try std.testing.expectEqual(@as(u64, 7), try solution.parallelSum(&.{ 3, 4 }, 5));
}

test "parallelSquares fills every slot" {
    var out: [37]u64 = undefined;
    for (1..solution.max_threads + 1) |thread_count| {
        @memset(&out, 0);
        try solution.parallelSquares(&out, thread_count);
        for (out, 0..) |value, j| try std.testing.expectEqual(@as(u64, j * j), value);
    }
}

test "parallelSquares accepts an empty slice" {
    var out: [0]u64 = .{};
    try solution.parallelSquares(&out, 4);
}

test "invalid thread counts are rejected" {
    var out: [4]u64 = .{ 9, 9, 9, 9 };
    try std.testing.expectError(error.InvalidThreadCount, solution.parallelSum(&.{1}, 0));
    try std.testing.expectError(error.InvalidThreadCount, solution.parallelSum(&.{1}, solution.max_threads + 1));
    try std.testing.expectError(error.InvalidThreadCount, solution.parallelSquares(&out, 0));
    try std.testing.expectError(error.InvalidThreadCount, solution.parallelSquares(&out, 100));
    try std.testing.expectEqualSlices(u64, &.{ 9, 9, 9, 9 }, &out);
}
