const std = @import("std");
const solution = @import("solution.zig");

const io = std.testing.io;

test "put and get keep FIFO order across the ring end" {
    var buffer: [3]u32 = undefined;
    var queue: solution.BlockingQueue = .init(&buffer);
    try std.testing.expectEqual(@as(usize, 0), queue.count(io));
    try queue.put(io, 1);
    try queue.put(io, 2);
    try std.testing.expectEqual(@as(u32, 1), try queue.get(io));
    try queue.put(io, 3);
    try queue.put(io, 4);
    try std.testing.expectEqual(@as(usize, 3), queue.count(io));
    try std.testing.expectEqual(@as(u32, 2), try queue.get(io));
    try std.testing.expectEqual(@as(u32, 3), try queue.get(io));
    try std.testing.expectEqual(@as(u32, 4), try queue.get(io));
    try std.testing.expectEqual(@as(usize, 0), queue.count(io));
}

test "a closed queue rejects puts and drains before failing gets" {
    var buffer: [4]u32 = undefined;
    var queue: solution.BlockingQueue = .init(&buffer);
    try queue.put(io, 7);
    try queue.put(io, 8);
    queue.close(io);
    queue.close(io);
    try std.testing.expectError(error.Closed, queue.put(io, 9));
    try std.testing.expectEqual(@as(u32, 7), try queue.get(io));
    try std.testing.expectEqual(@as(u32, 8), try queue.get(io));
    try std.testing.expectError(error.Closed, queue.get(io));
    try std.testing.expectError(error.Closed, queue.get(io));
    try std.testing.expect(queue.closed);
}

fn getOnce(queue: *solution.BlockingQueue, result: *solution.Error!u32) void {
    result.* = queue.get(io);
}

test "close wakes a consumer waiting on an empty queue" {
    var buffer: [2]u32 = undefined;
    var queue: solution.BlockingQueue = .init(&buffer);
    var result: solution.Error!u32 = 0;
    const consumer = try std.Thread.spawn(.{}, getOnce, .{ &queue, &result });
    queue.close(io);
    consumer.join();
    try std.testing.expectError(error.Closed, result);
}

fn putOnce(queue: *solution.BlockingQueue, value: u32, result: *solution.Error!void) void {
    result.* = queue.put(io, value);
}

test "close wakes a producer waiting on a full queue" {
    var buffer: [1]u32 = undefined;
    var queue: solution.BlockingQueue = .init(&buffer);
    try queue.put(io, 1);
    var result: solution.Error!void = {};
    const producer = try std.Thread.spawn(.{}, putOnce, .{ &queue, 2, &result });
    queue.close(io);
    producer.join();
    try std.testing.expectError(error.Closed, result);
    try std.testing.expectEqual(@as(u32, 1), try queue.get(io));
    try std.testing.expectError(error.Closed, queue.get(io));
}

test "a waiting consumer receives a later put" {
    var buffer: [2]u32 = undefined;
    var queue: solution.BlockingQueue = .init(&buffer);
    var result: solution.Error!u32 = 0;
    const consumer = try std.Thread.spawn(.{}, getOnce, .{ &queue, &result });
    try queue.put(io, 42);
    consumer.join();
    try std.testing.expectEqual(@as(u32, 42), try result);
}

const per_producer = 5_000;

fn produce(queue: *solution.BlockingQueue, failures: *std.atomic.Value(u32)) void {
    for (1..per_producer + 1) |value| {
        queue.put(io, @intCast(value)) catch {
            _ = failures.fetchAdd(1, .monotonic);
        };
    }
}

fn consume(queue: *solution.BlockingQueue, sum: *std.atomic.Value(u64), received: *std.atomic.Value(u64)) void {
    while (queue.get(io)) |value| {
        _ = sum.fetchAdd(value, .monotonic);
        _ = received.fetchAdd(1, .monotonic);
    } else |_| {}
}

test "many producers and consumers exchange every element" {
    var buffer: [4]u32 = undefined;
    var queue: solution.BlockingQueue = .init(&buffer);
    var failures: std.atomic.Value(u32) = .init(0);
    var sum: std.atomic.Value(u64) = .init(0);
    var received: std.atomic.Value(u64) = .init(0);

    var consumers: [3]std.Thread = undefined;
    for (&consumers) |*thread| thread.* = try std.Thread.spawn(.{}, consume, .{ &queue, &sum, &received });
    var producers: [3]std.Thread = undefined;
    for (&producers) |*thread| thread.* = try std.Thread.spawn(.{}, produce, .{ &queue, &failures });
    for (producers) |thread| thread.join();
    queue.close(io);
    for (consumers) |thread| thread.join();

    try std.testing.expectEqual(@as(u32, 0), failures.load(.monotonic));
    try std.testing.expectEqual(@as(u64, 3 * per_producer), received.load(.monotonic));
    try std.testing.expectEqual(@as(u64, 3 * per_producer * (per_producer + 1) / 2), sum.load(.monotonic));
    try std.testing.expectEqual(@as(usize, 0), queue.count(io));
}
