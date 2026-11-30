const std = @import("std");
const solution = @import("solution.zig");
const RingBuffer = solution.RingBuffer;

test "init creates an empty ring over the storage" {
    var storage: [4]u8 = undefined;
    const ring = RingBuffer.init(&storage);
    try std.testing.expectEqual(@as(usize, 4), ring.capacity());
    try std.testing.expectEqual(@as(usize, 0), ring.count());
    try std.testing.expect(ring.storage.ptr == &storage);
}

test "push and pop keep FIFO order" {
    var storage: [3]u8 = undefined;
    var ring = RingBuffer.init(&storage);
    try ring.push('a');
    try ring.push('b');
    try std.testing.expectEqual(@as(usize, 2), ring.count());
    try std.testing.expectEqual(@as(?u8, 'a'), ring.pop());
    try std.testing.expectEqual(@as(?u8, 'b'), ring.pop());
    try std.testing.expectEqual(@as(?u8, null), ring.pop());
}

test "push returns error.Full when full" {
    var storage: [2]u8 = undefined;
    var ring = RingBuffer.init(&storage);
    try ring.push(1);
    try ring.push(2);
    try std.testing.expectError(error.Full, ring.push(3));
    try std.testing.expectEqual(@as(usize, 2), ring.count());
    try std.testing.expectEqual(@as(?u8, 1), ring.pop());
}

test "push and pop wrap around the storage end" {
    var storage: [3]u8 = undefined;
    var ring = RingBuffer.init(&storage);
    for (0..10) |i| {
        try ring.push(@intCast(i));
        try ring.push(@intCast(i + 100));
        try std.testing.expectEqual(@as(?u8, @intCast(i)), ring.pop());
        try std.testing.expectEqual(@as(?u8, @intCast(i + 100)), ring.pop());
    }
    try std.testing.expectEqual(@as(usize, 0), ring.count());
}

test "peek points into the storage" {
    var storage: [3]u8 = undefined;
    var ring = RingBuffer.init(&storage);
    try std.testing.expectEqual(@as(?*u8, null), ring.peek());
    try ring.push('x');
    try ring.push('y');
    _ = ring.pop();
    const oldest = ring.peek().?;
    try std.testing.expect(oldest == &storage[1]);
    oldest.* = 'z';
    try std.testing.expectEqual(@as(?u8, 'z'), ring.pop());
}

test "write appends what fits" {
    var storage: [4]u8 = undefined;
    var ring = RingBuffer.init(&storage);
    try std.testing.expectEqual(@as(usize, 3), ring.write("abc"));
    try std.testing.expectEqual(@as(usize, 1), ring.write("defg"));
    try std.testing.expectEqual(@as(usize, 0), ring.write("h"));
    try std.testing.expectEqual(@as(usize, 0), ring.write(""));
    var out: [8]u8 = undefined;
    try std.testing.expectEqualStrings("abcd", ring.read(&out));
}

test "read returns the filled prefix of out" {
    var storage: [4]u8 = undefined;
    var ring = RingBuffer.init(&storage);
    _ = ring.write("abcd");
    var small: [3]u8 = undefined;
    const first = ring.read(&small);
    try std.testing.expectEqualStrings("abc", first);
    try std.testing.expect(first.ptr == &small);
    var large: [8]u8 = undefined;
    try std.testing.expectEqualStrings("d", ring.read(&large));
    try std.testing.expectEqual(@as(usize, 0), ring.read(&large).len);
}

test "write and read across the wrap point" {
    var storage: [4]u8 = undefined;
    var ring = RingBuffer.init(&storage);
    _ = ring.write("abc");
    var out: [2]u8 = undefined;
    _ = ring.read(&out);
    try std.testing.expectEqual(@as(usize, 3), ring.write("xyz"));
    var all: [4]u8 = undefined;
    try std.testing.expectEqualStrings("cxyz", ring.read(&all));
}

test "firstChunk stops at the storage end" {
    var storage: [4]u8 = undefined;
    var ring = RingBuffer.init(&storage);
    try std.testing.expectEqual(@as(usize, 0), ring.firstChunk().len);
    _ = ring.write("abcd");
    var out: [3]u8 = undefined;
    _ = ring.read(&out);
    _ = ring.write("ef");
    const chunk = ring.firstChunk();
    try std.testing.expectEqualStrings("d", chunk);
    try std.testing.expect(chunk.ptr == storage[3..].ptr);
    _ = ring.pop();
    try std.testing.expectEqualStrings("ef", ring.firstChunk());
}

test "zero capacity ring is empty and full" {
    var storage: [0]u8 = .{};
    var ring = RingBuffer.init(&storage);
    try std.testing.expectEqual(@as(usize, 0), ring.capacity());
    try std.testing.expectError(error.Full, ring.push(1));
    try std.testing.expectEqual(@as(?u8, null), ring.pop());
    try std.testing.expectEqual(@as(?*u8, null), ring.peek());
    try std.testing.expectEqual(@as(usize, 0), ring.write("abc"));
}
