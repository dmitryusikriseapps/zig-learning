const std = @import("std");
const solution = @import("solution.zig");

const io = std.testing.io;
const gpa = std.testing.allocator;

fn rangeAlloc(start: u64, len: usize) ![]u64 {
    const values = try gpa.alloc(u64, len);
    for (values, start..) |*value, i| value.* = i;
    return values;
}

test "sum adds values" {
    try std.testing.expectEqual(@as(u64, 0), solution.sum(&.{}));
    try std.testing.expectEqual(@as(u64, 10), solution.sum(&.{ 1, 2, 3, 4 }));
}

test "sumBoth adds both halves" {
    const a = try rangeAlloc(1, 10_000);
    defer gpa.free(a);
    const b = try rangeAlloc(10_001, 10_000);
    defer gpa.free(b);
    try std.testing.expectEqual(@as(u64, 200_010_000), solution.sumBoth(io, a, b));
    try std.testing.expectEqual(@as(u64, 6), solution.sumBoth(io, &.{}, &.{ 1, 2, 3 }));
    try std.testing.expectEqual(@as(u64, 0), solution.sumBoth(io, &.{}, &.{}));
}

test "sumChunks adds every chunk" {
    var chunks: [solution.max_chunks][]const u64 = undefined;
    var storage: [solution.max_chunks][]u64 = undefined;
    for (&storage, &chunks, 0..) |*values, *chunk, i| {
        values.* = try rangeAlloc(i * 1000, 1000);
        chunk.* = values.*;
    }
    defer for (storage) |values| gpa.free(values);
    try std.testing.expectEqual(@as(u64, 127_992_000), try solution.sumChunks(io, &chunks));
    try std.testing.expectEqual(@as(u64, 499_500), try solution.sumChunks(io, chunks[0..1]));
    try std.testing.expectEqual(@as(u64, 0), try solution.sumChunks(io, &.{}));
}

test "sumChunks rejects too many chunks" {
    const chunks: [solution.max_chunks + 1][]const u64 = @splat(&.{1});
    try std.testing.expectError(error.TooManyChunks, solution.sumChunks(io, &chunks));
}

test "handOff receives every value from the producer" {
    try std.testing.expectEqual(@as(u64, 0), try solution.handOff(io, 0));
    try std.testing.expectEqual(@as(u64, 1), try solution.handOff(io, 1));
    try std.testing.expectEqual(@as(u64, 5_000_050_000), try solution.handOff(io, 100_000));
}

test "async work still completes without concurrency" {
    var single: std.Io.Threaded = .init_single_threaded;
    const single_io = single.io();
    try std.testing.expectEqual(@as(u64, 15), solution.sumBoth(single_io, &.{ 1, 2, 3 }, &.{ 4, 5 }));
    try std.testing.expectEqual(@as(u64, 21), try solution.sumChunks(single_io, &.{ &.{ 1, 2 }, &.{}, &.{ 3, 4, 5, 6 } }));
}

test "handOff needs real concurrency" {
    var single: std.Io.Threaded = .init_single_threaded;
    try std.testing.expectError(error.ConcurrencyUnavailable, solution.handOff(single.io(), 10));
}
