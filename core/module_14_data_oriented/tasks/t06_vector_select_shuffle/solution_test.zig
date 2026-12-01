const std = @import("std");
const solution = @import("solution.zig");

test "threshold binarizes short inputs" {
    var pixels = [_]u8{ 0, 99, 100, 101, 255 };
    solution.threshold(&pixels, 100);
    try std.testing.expectEqualSlices(u8, &.{ 0, 0, 255, 255, 255 }, &pixels);
    var empty = [_]u8{};
    solution.threshold(&empty, 1);
}

test "threshold binarizes full chunks and the tail" {
    var pixels: [37]u8 = undefined;
    for (&pixels, 0..) |*pixel, i| pixel.* = @intCast(i * 7);
    solution.threshold(&pixels, 128);
    for (pixels, 0..) |pixel, i| {
        const expected: u8 = if (i * 7 >= 128) 255 else 0;
        try std.testing.expectEqual(expected, pixel);
    }
}

test "threshold with level zero makes everything white" {
    var pixels: [20]u8 = @splat(0);
    solution.threshold(&pixels, 0);
    for (pixels) |pixel| try std.testing.expectEqual(@as(u8, 255), pixel);
}

test "clampAll limits values to a range" {
    var values = [_]i32{ -100, -5, 0, 5, 100, 7, 3, -6, 6, 10, -10 };
    solution.clampAll(&values, -5, 6);
    try std.testing.expectEqualSlices(i32, &.{ -5, -5, 0, 5, 6, 6, 3, -5, 6, 6, -5 }, &values);
}

test "clampAll handles extreme values and a single-value range" {
    var values = [_]i32{ std.math.minInt(i32), std.math.maxInt(i32), 0, 1, 2, 3, 4, 5, 6 };
    solution.clampAll(&values, 3, 3);
    for (values) |value| try std.testing.expectEqual(@as(i32, 3), value);
    var empty = [_]i32{};
    solution.clampAll(&empty, 0, 1);
}

test "absDiff computes distances without wrapping" {
    var a: [21]u8 = undefined;
    var b: [21]u8 = undefined;
    for (&a, &b, 0..) |*x, *y, i| {
        x.* = @intCast(i * 12);
        y.* = @intCast(255 - i * 12);
    }
    var out: [21]u8 = undefined;
    try solution.absDiff(&a, &b, &out);
    for (a, b, out) |x, y, o| {
        const expected: u8 = @intCast(@abs(@as(i16, x) - @as(i16, y)));
        try std.testing.expectEqual(expected, o);
    }
}

test "absDiff handles equal and extreme bytes" {
    var out: [3]u8 = undefined;
    try solution.absDiff(&.{ 0, 255, 9 }, &.{ 255, 0, 9 }, &out);
    try std.testing.expectEqualSlices(u8, &.{ 255, 255, 0 }, &out);
}

test "absDiff rejects mismatched lengths" {
    var out: [2]u8 = undefined;
    try std.testing.expectError(error.LengthMismatch, solution.absDiff(&.{ 1, 2 }, &.{1}, &out));
    try std.testing.expectError(error.LengthMismatch, solution.absDiff(&.{ 1, 2, 3 }, &.{ 1, 2, 3 }, &out));
}

test "reverse4 reverses a vector" {
    const result = solution.reverse4(.{ 1, 2, 3, 4 });
    try std.testing.expectEqual([4]u32{ 4, 3, 2, 1 }, @as([4]u32, result));
}

test "interleave alternates two vectors" {
    const result = solution.interleave(.{ 1, 2, 3, 4 }, .{ 10, 20, 30, 40 });
    try std.testing.expectEqual([8]u16{ 1, 10, 2, 20, 3, 30, 4, 40 }, @as([8]u16, result));
}

test "rotateLeft moves elements towards index zero" {
    const v: @Vector(8, u8) = .{ 0, 1, 2, 3, 4, 5, 6, 7 };
    try std.testing.expectEqual([8]u8{ 0, 1, 2, 3, 4, 5, 6, 7 }, @as([8]u8, solution.rotateLeft(v, 0)));
    try std.testing.expectEqual([8]u8{ 1, 2, 3, 4, 5, 6, 7, 0 }, @as([8]u8, solution.rotateLeft(v, 1)));
    try std.testing.expectEqual([8]u8{ 5, 6, 7, 0, 1, 2, 3, 4 }, @as([8]u8, solution.rotateLeft(v, 5)));
    try std.testing.expectEqual([8]u8{ 7, 0, 1, 2, 3, 4, 5, 6 }, @as([8]u8, solution.rotateLeft(v, 7)));
}

test "swapRedBlue converts RGBA to BGRA" {
    var pixels = [_][4]u8{ .{ 1, 2, 3, 4 }, .{ 255, 0, 128, 7 } };
    solution.swapRedBlue(&pixels);
    try std.testing.expectEqual([4]u8{ 3, 2, 1, 4 }, pixels[0]);
    try std.testing.expectEqual([4]u8{ 128, 0, 255, 7 }, pixels[1]);
    var empty = [_][4]u8{};
    solution.swapRedBlue(&empty);
}
