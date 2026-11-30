const std = @import("std");
const solution = @import("solution.zig");
const Direction = solution.Direction;

test "turnRight rotates clockwise" {
    try std.testing.expectEqual(Direction.east, Direction.north.turnRight());
    try std.testing.expectEqual(Direction.south, Direction.east.turnRight());
    try std.testing.expectEqual(Direction.west, Direction.south.turnRight());
}

test "turnRight wraps west to north" {
    try std.testing.expectEqual(Direction.north, Direction.west.turnRight());
}

test "turnLeft rotates counter-clockwise" {
    try std.testing.expectEqual(Direction.north, Direction.east.turnLeft());
    try std.testing.expectEqual(Direction.south, Direction.west.turnLeft());
}

test "turnLeft wraps north to west" {
    try std.testing.expectEqual(Direction.west, Direction.north.turnLeft());
}

test "opposite rotates by 180 degrees" {
    try std.testing.expectEqual(Direction.south, Direction.north.opposite());
    try std.testing.expectEqual(Direction.west, Direction.east.opposite());
    try std.testing.expectEqual(Direction.north, Direction.south.opposite());
    try std.testing.expectEqual(Direction.east, Direction.west.opposite());
}

test "degrees returns the heading" {
    try std.testing.expectEqual(@as(u16, 0), Direction.north.degrees());
    try std.testing.expectEqual(@as(u16, 90), Direction.east.degrees());
    try std.testing.expectEqual(@as(u16, 180), Direction.south.degrees());
    try std.testing.expectEqual(@as(u16, 270), Direction.west.degrees());
}

test "fromDegrees maps multiples of 90" {
    try std.testing.expectEqual(Direction.north, Direction.fromDegrees(0).?);
    try std.testing.expectEqual(Direction.west, Direction.fromDegrees(270).?);
}

test "fromDegrees normalizes modulo 360" {
    try std.testing.expectEqual(Direction.north, Direction.fromDegrees(360).?);
    try std.testing.expectEqual(Direction.east, Direction.fromDegrees(450).?);
    try std.testing.expectEqual(Direction.south, Direction.fromDegrees(65_340).?);
}

test "fromDegrees rejects other angles" {
    try std.testing.expectEqual(@as(?Direction, null), Direction.fromDegrees(45));
    try std.testing.expectEqual(@as(?Direction, null), Direction.fromDegrees(359));
    try std.testing.expectEqual(@as(?Direction, null), Direction.fromDegrees(65_535));
}

test "navigate applies turns in order" {
    try std.testing.expectEqual(Direction.west, solution.navigate(.north, &.{ .right, .back }));
    try std.testing.expectEqual(Direction.east, solution.navigate(.east, &.{ .left, .left, .left, .left }));
    try std.testing.expectEqual(Direction.south, solution.navigate(.east, &.{ .right, .back, .left, .left }));
}

test "navigate without turns keeps the start" {
    try std.testing.expectEqual(Direction.south, solution.navigate(.south, &.{}));
}
