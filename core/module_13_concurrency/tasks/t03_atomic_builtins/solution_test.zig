const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

const thread_count = 6;

test "take returns increasing ids" {
    var ids: solution.IdGenerator = .{};
    try std.testing.expectEqual(@as(u32, 1), ids.take());
    try std.testing.expectEqual(@as(u32, 2), ids.take());
    try std.testing.expectEqual(@as(u32, 3), ids.take());
    try std.testing.expectEqual(@as(u32, 4), ids.next);
}

fn takeMany(ids: *solution.IdGenerator, out: []u32) void {
    for (out) |*id| id.* = ids.take();
}

test "concurrent takes never repeat an id" {
    const per_thread = 5_000;
    var ids: solution.IdGenerator = .{};
    const taken = try gpa.alloc(u32, thread_count * per_thread);
    defer gpa.free(taken);
    var threads: [thread_count]std.Thread = undefined;
    for (&threads, 0..) |*thread, i| {
        thread.* = try std.Thread.spawn(.{}, takeMany, .{ &ids, taken[i * per_thread ..][0..per_thread] });
    }
    for (threads) |thread| thread.join();

    const seen = try gpa.alloc(bool, taken.len + 1);
    defer gpa.free(seen);
    @memset(seen, false);
    for (taken) |id| {
        try std.testing.expect(id >= 1 and id <= taken.len);
        try std.testing.expect(!seen[id]);
        seen[id] = true;
    }
    try std.testing.expectEqual(@as(u32, thread_count * per_thread + 1), ids.next);
}

test "tryLock takes a free lock only" {
    var lock: solution.SpinLock = .{};
    try std.testing.expect(!lock.isLocked());
    try std.testing.expect(lock.tryLock());
    try std.testing.expect(lock.isLocked());
    try std.testing.expect(!lock.tryLock());
    lock.unlock();
    try std.testing.expect(!lock.isLocked());
    lock.lock();
    try std.testing.expect(lock.isLocked());
    try std.testing.expect(!lock.tryLock());
    lock.unlock();
    try std.testing.expect(lock.tryLock());
    lock.unlock();
}

const Shared = struct {
    lock: solution.SpinLock = .{},
    counter: u64 = 0,
};

fn incrementLocked(shared: *Shared, times: usize) void {
    for (0..times) |_| {
        shared.lock.lock();
        defer shared.lock.unlock();
        shared.counter += 1;
    }
}

test "the spin lock protects a plain counter" {
    var shared: Shared = .{};
    var threads: [thread_count]std.Thread = undefined;
    for (&threads) |*thread| thread.* = try std.Thread.spawn(.{}, incrementLocked, .{ &shared, 20_000 });
    for (threads) |thread| thread.join();
    try std.testing.expectEqual(@as(u64, thread_count * 20_000), shared.counter);
    try std.testing.expect(!shared.lock.isLocked());
}

test "addCapped respects the cap" {
    var value: u32 = 10;
    try std.testing.expect(solution.addCapped(&value, 5, 20));
    try std.testing.expectEqual(@as(u32, 15), value);
    try std.testing.expect(solution.addCapped(&value, 5, 20));
    try std.testing.expectEqual(@as(u32, 20), value);
    try std.testing.expect(!solution.addCapped(&value, 1, 20));
    try std.testing.expectEqual(@as(u32, 20), value);
    try std.testing.expect(solution.addCapped(&value, 0, 20));
    try std.testing.expect(!solution.addCapped(&value, 0, 19));
    try std.testing.expectEqual(@as(u32, 20), value);
}

test "addCapped rejects overflow" {
    var value: u32 = std.math.maxInt(u32) - 1;
    try std.testing.expect(!solution.addCapped(&value, 2, std.math.maxInt(u32)));
    try std.testing.expectEqual(@as(u32, std.math.maxInt(u32) - 1), value);
    try std.testing.expect(solution.addCapped(&value, 1, std.math.maxInt(u32)));
    try std.testing.expectEqual(@as(u32, std.math.maxInt(u32)), value);
}

fn addOnes(value: *u32, cap: u32, attempts: usize, successes: *std.atomic.Value(u32)) void {
    for (0..attempts) |_| {
        if (solution.addCapped(value, 1, cap)) _ = successes.fetchAdd(1, .monotonic);
    }
}

test "concurrent addCapped stops exactly at the cap" {
    var value: u32 = 0;
    var successes: std.atomic.Value(u32) = .init(0);
    var threads: [thread_count]std.Thread = undefined;
    for (&threads) |*thread| thread.* = try std.Thread.spawn(.{}, addOnes, .{ &value, 25_000, 10_000, &successes });
    for (threads) |thread| thread.join();
    try std.testing.expectEqual(@as(u32, 25_000), value);
    try std.testing.expectEqual(@as(u32, 25_000), successes.load(.monotonic));
}
