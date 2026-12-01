const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

fn expectSnapshot(expected: solution.Snapshot, got: solution.Snapshot) !void {
    try std.testing.expectEqual(expected.count, got.count);
    try std.testing.expectEqual(expected.total, got.total);
    try std.testing.expectEqual(expected.min, got.min);
    try std.testing.expectEqual(expected.max, got.max);
}

test "a new Stats has no samples" {
    var stats: solution.Stats = .{};
    try expectSnapshot(.{ .count = 0, .total = 0, .min = null, .max = null }, stats.snapshot());
}

test "record tracks count, total, min and max" {
    var stats: solution.Stats = .{};
    stats.record(5);
    try expectSnapshot(.{ .count = 1, .total = 5, .min = 5, .max = 5 }, stats.snapshot());
    stats.record(9);
    stats.record(0);
    stats.record(7);
    try expectSnapshot(.{ .count = 4, .total = 21, .min = 0, .max = 9 }, stats.snapshot());
}

test "reset returns the replaced values" {
    var stats: solution.Stats = .{};
    try expectSnapshot(.{ .count = 0, .total = 0, .min = null, .max = null }, stats.reset());
    stats.record(3);
    stats.record(11);
    try expectSnapshot(.{ .count = 2, .total = 14, .min = 3, .max = 11 }, stats.reset());
    try expectSnapshot(.{ .count = 0, .total = 0, .min = null, .max = null }, stats.snapshot());
    stats.record(4);
    try expectSnapshot(.{ .count = 1, .total = 4, .min = 4, .max = 4 }, stats.snapshot());
}

test "recordParallel loses no updates" {
    const samples = try gpa.alloc(u64, 20_000);
    defer gpa.free(samples);
    var expected_total: u64 = 0;
    for (samples, 0..) |*sample, i| {
        sample.* = (i * 7919) % 10_007 + 3;
        expected_total += sample.*;
    }
    for ([_]usize{ 1, 2, 5, 8 }) |thread_count| {
        var stats: solution.Stats = .{};
        try solution.recordParallel(&stats, samples, thread_count);
        try expectSnapshot(.{
            .count = samples.len,
            .total = expected_total,
            .min = 3,
            .max = 10_009,
        }, stats.snapshot());
    }
}

test "recordParallel with more threads than samples" {
    var stats: solution.Stats = .{};
    try solution.recordParallel(&stats, &.{ 8, 2 }, 6);
    try expectSnapshot(.{ .count = 2, .total = 10, .min = 2, .max = 8 }, stats.snapshot());
    try solution.recordParallel(&stats, &.{}, 3);
    try expectSnapshot(.{ .count = 2, .total = 10, .min = 2, .max = 8 }, stats.snapshot());
}

test "recordParallel rejects invalid thread counts" {
    var stats: solution.Stats = .{};
    try std.testing.expectError(error.InvalidThreadCount, solution.recordParallel(&stats, &.{1}, 0));
    try std.testing.expectError(error.InvalidThreadCount, solution.recordParallel(&stats, &.{1}, 9));
    try std.testing.expectEqual(@as(u64, 0), stats.snapshot().count);
}

test "claim succeeds once per slot" {
    var set: solution.ClaimSet = .{};
    try std.testing.expect(!set.isClaimed(0));
    try std.testing.expect(set.claim(0));
    try std.testing.expect(!set.claim(0));
    try std.testing.expect(set.isClaimed(0));
    try std.testing.expect(set.claim(63));
    try std.testing.expect(set.isClaimed(63));
    try std.testing.expect(!set.isClaimed(62));
    try std.testing.expectEqual(@as(u64, 1 << 63 | 1), set.bits.load(.monotonic));
}

fn claimAll(set: *solution.ClaimSet, wins: *std.atomic.Value(u64)) void {
    var index: u7 = 0;
    while (index < 64) : (index += 1) {
        if (set.claim(@intCast(index))) _ = wins.fetchAdd(1, .monotonic);
    }
}

test "each slot is claimed by exactly one thread" {
    for (0..20) |_| {
        var set: solution.ClaimSet = .{};
        var wins: std.atomic.Value(u64) = .init(0);
        var threads: [6]std.Thread = undefined;
        for (&threads) |*thread| thread.* = try std.Thread.spawn(.{}, claimAll, .{ &set, &wins });
        for (threads) |thread| thread.join();
        try std.testing.expectEqual(@as(u64, 64), wins.load(.monotonic));
        try std.testing.expectEqual(@as(u64, std.math.maxInt(u64)), set.bits.load(.monotonic));
    }
}
