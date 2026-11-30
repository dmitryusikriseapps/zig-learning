const std = @import("std");
const Counter = @import("solution.zig");

test "init starts at zero" {
    const counter = Counter.init(3);
    try std.testing.expectEqual(@as(u32, 0), counter.value);
    try std.testing.expectEqual(@as(u32, 3), counter.limit);
}

test "increment counts up to the limit" {
    var counter = Counter.init(2);
    try std.testing.expect(counter.increment());
    try std.testing.expect(counter.increment());
    try std.testing.expectEqual(@as(u32, 2), counter.value);
}

test "increment stops at the limit" {
    var counter = Counter.init(1);
    _ = counter.increment();
    try std.testing.expect(!counter.increment());
    try std.testing.expectEqual(@as(u32, 1), counter.value);
}

test "increment with a zero limit never counts" {
    var counter = Counter{ .limit = 0 };
    try std.testing.expect(!counter.increment());
    try std.testing.expectEqual(@as(u32, 0), counter.value);
}

test "add returns zero when everything fits" {
    var counter = Counter.init(10);
    try std.testing.expectEqual(@as(u32, 0), counter.add(4));
    try std.testing.expectEqual(@as(u32, 0), counter.add(6));
    try std.testing.expectEqual(@as(u32, 10), counter.value);
}

test "add returns the overflow past the limit" {
    var counter = Counter{ .value = 8, .limit = 10 };
    try std.testing.expectEqual(@as(u32, 5), counter.add(7));
    try std.testing.expectEqual(@as(u32, 10), counter.value);
}

test "add does not overflow u32" {
    var counter = Counter{ .value = 0xFFFF_FFFE, .limit = 0xFFFF_FFFF };
    try std.testing.expectEqual(@as(u32, 0xFFFF_FFFE), counter.add(0xFFFF_FFFF));
    try std.testing.expectEqual(@as(u32, 0xFFFF_FFFF), counter.value);
}

test "remaining reports the distance to the limit" {
    try std.testing.expectEqual(@as(u32, 5), (Counter{ .limit = 5 }).remaining());
    try std.testing.expectEqual(@as(u32, 2), (Counter{ .value = 3, .limit = 5 }).remaining());
    try std.testing.expectEqual(@as(u32, 0), (Counter{ .value = 5, .limit = 5 }).remaining());
}

test "reset sets the value to zero and keeps the limit" {
    var counter = Counter{ .value = 4, .limit = 9 };
    counter.reset();
    try std.testing.expectEqual(Counter{ .value = 0, .limit = 9 }, counter);
}
