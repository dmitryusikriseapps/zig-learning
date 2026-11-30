const std = @import("std");
const solution = @import("solution.zig");

const M2x3 = solution.Matrix(i32, 2, 3);
const M3x2 = solution.Matrix(i32, 3, 2);
const M2x2 = solution.Matrix(i32, 2, 2);

const a = M2x3{ .data = .{ .{ 1, 2, 3 }, .{ 4, 5, 6 } } };

test "get reads elements row by row" {
    try std.testing.expectEqual(@as(i32, 1), a.get(0, 0));
    try std.testing.expectEqual(@as(i32, 3), a.get(0, 2));
    try std.testing.expectEqual(@as(i32, 4), a.get(1, 0));
    try std.testing.expectEqual(@as(i32, 6), a.get(1, 2));
}

test "set replaces one element" {
    var m = a;
    m.set(1, 1, -50);
    try std.testing.expectEqual(@as(i32, -50), m.get(1, 1));
    try std.testing.expectEqual([2][3]i32{ .{ 1, 2, 3 }, .{ 4, -50, 6 } }, m.data);
}

test "identity has ones on the diagonal" {
    const id = solution.Matrix(f32, 3, 3).identity();
    try std.testing.expectEqual([3][3]f32{ .{ 1, 0, 0 }, .{ 0, 1, 0 }, .{ 0, 0, 1 } }, id.data);
}

test "identity of a 1x1 matrix" {
    try std.testing.expectEqual([1][1]u8{.{1}}, solution.Matrix(u8, 1, 1).identity().data);
}

test "add sums element-wise" {
    const sum = a.add(.{ .data = .{ .{ 10, 20, 30 }, .{ -4, -5, -6 } } });
    try std.testing.expectEqual([2][3]i32{ .{ 11, 22, 33 }, .{ 0, 0, 0 } }, sum.data);
}

test "scale multiplies every element" {
    try std.testing.expectEqual([2][3]i32{ .{ -2, -4, -6 }, .{ -8, -10, -12 } }, a.scale(-2).data);
    try std.testing.expectEqual([2][3]i32{ .{ 0, 0, 0 }, .{ 0, 0, 0 } }, a.scale(0).data);
}

test "scale works with floats" {
    const m = solution.Matrix(f64, 1, 2){ .data = .{.{ 1.5, -2 }} };
    try std.testing.expectEqual([1][2]f64{.{ 0.75, -1 }}, m.scale(0.5).data);
}

test "transpose swaps rows and columns" {
    const t: M3x2 = a.transpose();
    try std.testing.expectEqual([3][2]i32{ .{ 1, 4 }, .{ 2, 5 }, .{ 3, 6 } }, t.data);
}

test "transpose of a row vector is a column vector" {
    const row = solution.Matrix(u16, 1, 3){ .data = .{.{ 7, 8, 9 }} };
    try std.testing.expectEqual([3][1]u16{ .{7}, .{8}, .{9} }, row.transpose().data);
}

test "multiply computes the matrix product" {
    const b = M3x2{ .data = .{ .{ 7, 8 }, .{ 9, 10 }, .{ 11, 12 } } };
    const product: M2x2 = a.multiply(2, b);
    try std.testing.expectEqual([2][2]i32{ .{ 58, 64 }, .{ 139, 154 } }, product.data);
}

test "multiply changes the result dimensions" {
    const column = solution.Matrix(i32, 3, 1){ .data = .{ .{1}, .{0}, .{-1} } };
    const result = a.multiply(1, column);
    try std.testing.expectEqual([2][1]i32{ .{-2}, .{-2} }, result.data);
    const outer = column.multiply(3, solution.Matrix(i32, 1, 3){ .data = .{.{ 1, 2, 3 }} });
    try std.testing.expectEqual([3][3]i32{ .{ 1, 2, 3 }, .{ 0, 0, 0 }, .{ -1, -2, -3 } }, outer.data);
}

test "multiply by identity keeps the matrix" {
    const result = a.multiply(3, solution.Matrix(i32, 3, 3).identity());
    try std.testing.expectEqual(a.data, result.data);
}
