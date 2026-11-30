const std = @import("std");
const solution = @import("solution.zig");
const Point = solution.Point;

test "init sets both coordinates" {
    const p = Point.init(3, -4);
    try std.testing.expectEqual(@as(i32, 3), p.x);
    try std.testing.expectEqual(@as(i32, -4), p.y);
}

test "add sums components" {
    const sum = Point.init(1, 2).add(.{ .x = 10, .y = -20 });
    try std.testing.expectEqual(Point{ .x = 11, .y = -18 }, sum);
}

test "add with default point is identity" {
    try std.testing.expectEqual(Point{ .x = 5, .y = 7 }, Point.init(5, 7).add(.{}));
}

test "add does not modify the receiver" {
    const p = Point{ .x = 1, .y = 1 };
    _ = p.add(.{ .x = 2, .y = 2 });
    try std.testing.expectEqual(Point{ .x = 1, .y = 1 }, p);
}

test "scale multiplies components" {
    try std.testing.expectEqual(Point{ .x = 6, .y = -9 }, Point.init(2, -3).scale(3));
    try std.testing.expectEqual(Point{ .x = -2, .y = 3 }, Point.init(2, -3).scale(-1));
    try std.testing.expectEqual(Point{}, Point.init(2, -3).scale(0));
}

test "eql compares both components" {
    try std.testing.expect(Point.init(1, 2).eql(.{ .x = 1, .y = 2 }));
    try std.testing.expect(!Point.init(1, 2).eql(.{ .x = 2, .y = 1 }));
    try std.testing.expect(!Point.init(1, 2).eql(.{ .x = 1 }));
}

test "eql treats omitted fields as zero" {
    try std.testing.expect((Point{ .y = 0 }).eql(.{}));
}

test "manhattanDistance sums absolute differences" {
    try std.testing.expectEqual(@as(u64, 7), Point.init(1, 2).manhattanDistance(.{ .x = 4, .y = 6 }));
    try std.testing.expectEqual(@as(u64, 7), Point.init(4, 6).manhattanDistance(.{ .x = 1, .y = 2 }));
    try std.testing.expectEqual(@as(u64, 0), Point.init(-3, 9).manhattanDistance(.{ .x = -3, .y = 9 }));
}

test "manhattanDistance does not overflow" {
    const min = Point.init(-2_147_483_648, -2_147_483_648);
    const max = Point.init(2_147_483_647, 2_147_483_647);
    try std.testing.expectEqual(@as(u64, 8_589_934_590), min.manhattanDistance(max));
}
