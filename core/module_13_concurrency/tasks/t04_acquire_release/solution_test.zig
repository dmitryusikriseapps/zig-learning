const std = @import("std");
const solution = @import("solution.zig");

test "an unpublished mailbox is empty" {
    var mailbox: solution.Mailbox = .{};
    try std.testing.expectEqual(@as(?[4]u64, null), mailbox.tryTake());
}

test "a published message can be taken repeatedly" {
    var mailbox: solution.Mailbox = .{};
    mailbox.publish(.{ 1, 2, 3, 4 });
    try std.testing.expectEqual(@as(?[4]u64, .{ 1, 2, 3, 4 }), mailbox.tryTake());
    try std.testing.expectEqual(@as(?[4]u64, .{ 1, 2, 3, 4 }), mailbox.tryTake());
}

fn publishFrom(mailbox: *solution.Mailbox, base: u64) void {
    mailbox.publish(.{ base, base + 1, base * 2, base * 3 });
}

test "a message published by another thread arrives complete" {
    for (0..200) |round| {
        var mailbox: solution.Mailbox = .{};
        const base: u64 = round + 10;
        const thread = try std.Thread.spawn(.{}, publishFrom, .{ &mailbox, base });
        const message = while (true) {
            if (mailbox.tryTake()) |message| break message;
            std.atomic.spinLoopHint();
        };
        thread.join();
        try std.testing.expectEqual([4]u64{ base, base + 1, base * 2, base * 3 }, message);
    }
}

test "push and pop keep FIFO order" {
    var buffer: [3]u64 = undefined;
    var queue: solution.SpscQueue = .init(&buffer);
    try std.testing.expectEqual(@as(usize, 0), queue.len());
    try std.testing.expectEqual(@as(?u64, null), queue.tryPop());
    try std.testing.expect(queue.tryPush(10));
    try std.testing.expect(queue.tryPush(20));
    try std.testing.expect(queue.tryPush(30));
    try std.testing.expect(!queue.tryPush(40));
    try std.testing.expectEqual(@as(usize, 3), queue.len());
    try std.testing.expectEqual(@as(?u64, 10), queue.tryPop());
    try std.testing.expect(queue.tryPush(40));
    try std.testing.expectEqual(@as(?u64, 20), queue.tryPop());
    try std.testing.expectEqual(@as(?u64, 30), queue.tryPop());
    try std.testing.expectEqual(@as(?u64, 40), queue.tryPop());
    try std.testing.expectEqual(@as(?u64, null), queue.tryPop());
    try std.testing.expectEqual(@as(usize, 0), queue.len());
    try std.testing.expectEqual(@as(usize, 4), queue.head.load(.monotonic));
    try std.testing.expectEqual(@as(usize, 4), queue.tail.load(.monotonic));
}

test "counters wrap around" {
    const start = std.math.maxInt(usize) - 1;
    var buffer: [4]u64 = undefined;
    var queue: solution.SpscQueue = .{ .buffer = &buffer, .head = .init(start), .tail = .init(start) };
    for (0..4) |i| try std.testing.expect(queue.tryPush(i));
    try std.testing.expect(!queue.tryPush(99));
    try std.testing.expectEqual(@as(usize, 4), queue.len());
    try std.testing.expectEqual(@as(usize, 2), queue.tail.load(.monotonic));
    for (0..4) |i| try std.testing.expectEqual(@as(?u64, i), queue.tryPop());
    try std.testing.expectEqual(@as(?u64, null), queue.tryPop());
    try std.testing.expectEqual(@as(usize, 2), queue.head.load(.monotonic));
}

const item_count = 200_000;

fn produce(queue: *solution.SpscQueue) void {
    var next: u64 = 0;
    while (next < item_count) {
        if (queue.tryPush(next * 3 + 1)) {
            next += 1;
        } else {
            std.atomic.spinLoopHint();
        }
    }
}

test "one producer and one consumer exchange every element in order" {
    var buffer: [8]u64 = undefined;
    var queue: solution.SpscQueue = .init(&buffer);
    const producer = try std.Thread.spawn(.{}, produce, .{&queue});
    var received: u64 = 0;
    var out_of_order: u64 = 0;
    while (received < item_count) {
        if (queue.tryPop()) |value| {
            if (value != received * 3 + 1) out_of_order += 1;
            received += 1;
        } else {
            std.atomic.spinLoopHint();
        }
    }
    producer.join();
    try std.testing.expectEqual(@as(u64, 0), out_of_order);
    try std.testing.expectEqual(@as(?u64, null), queue.tryPop());
    try std.testing.expectEqual(@as(usize, 0), queue.len());
}
