const std = @import("std");
const solution = @import("solution.zig");

test "swap exchanges two values" {
    var a: i32 = 1;
    var b: i32 = -2;
    solution.swap(&a, &b);
    try std.testing.expectEqual(@as(i32, -2), a);
    try std.testing.expectEqual(@as(i32, 1), b);
}

test "swap through the same pointer keeps the value" {
    var a: i32 = 7;
    solution.swap(&a, &a);
    try std.testing.expectEqual(@as(i32, 7), a);
}

test "increment adds one" {
    var counter: u32 = 41;
    solution.increment(&counter);
    try std.testing.expectEqual(@as(u32, 42), counter);
    solution.increment(&counter);
    try std.testing.expectEqual(@as(u32, 43), counter);
}

test "increment wraps to zero" {
    var counter: u32 = 4_294_967_295;
    solution.increment(&counter);
    try std.testing.expectEqual(@as(u32, 0), counter);
}

test "addInto adds through a const pointer" {
    var target: i64 = 10;
    const value: i64 = -25;
    solution.addInto(&target, &value);
    try std.testing.expectEqual(@as(i64, -15), target);
    try std.testing.expectEqual(@as(i64, -25), value);
}

test "addInto can read from its own target" {
    var target: i64 = 21;
    solution.addInto(&target, &target);
    try std.testing.expectEqual(@as(i64, 42), target);
}

test "sortTwo reorders out-of-order values" {
    var a: i32 = 9;
    var b: i32 = -3;
    solution.sortTwo(&a, &b);
    try std.testing.expectEqual(@as(i32, -3), a);
    try std.testing.expectEqual(@as(i32, 9), b);
}

test "sortTwo keeps ordered and equal values" {
    var a: i32 = 1;
    var b: i32 = 2;
    solution.sortTwo(&a, &b);
    try std.testing.expectEqual(@as(i32, 1), a);
    try std.testing.expectEqual(@as(i32, 2), b);
    var c: i32 = 5;
    var d: i32 = 5;
    solution.sortTwo(&c, &d);
    try std.testing.expectEqual(@as(i32, 5), c);
    try std.testing.expectEqual(@as(i32, 5), d);
    solution.sortTwo(&c, &c);
    try std.testing.expectEqual(@as(i32, 5), c);
}

test "isSameVariable compares addresses, not values" {
    var a: i32 = 3;
    var b: i32 = 3;
    _ = .{ &a, &b };
    try std.testing.expect(solution.isSameVariable(&a, &a));
    try std.testing.expect(!solution.isSameVariable(&a, &b));
}

test "isSameVariable distinguishes array elements" {
    const items = [_]i32{ 0, 0 };
    try std.testing.expect(!solution.isSameVariable(&items[0], &items[1]));
    try std.testing.expect(solution.isSameVariable(&items[1], &items[1]));
}
