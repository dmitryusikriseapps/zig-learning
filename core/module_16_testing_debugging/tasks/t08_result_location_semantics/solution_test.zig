const std = @import("std");
const solution = @import("solution.zig");

const Point = solution.Point;
const Mat2 = solution.Mat2;
const Range = solution.Range;

test "decl literals create points" {
    const p: Point = .init(3, -4);
    try std.testing.expectEqual(@as(i32, 3), p.x);
    try std.testing.expectEqual(@as(i32, -4), p.y);
    var q: Point = .origin;
    try std.testing.expectEqual(@as(i32, 0), q.x + q.y);
    q = .init(1, 2);
    try std.testing.expectEqual(Point{ .x = 1, .y = 2 }, q);
}

test "swap exchanges the coordinates in place" {
    var p: Point = .init(1, 2);
    p.swap();
    try std.testing.expectEqual(Point{ .x = 2, .y = 1 }, p);
    p.swap();
    try std.testing.expectEqual(Point{ .x = 1, .y = 2 }, p);
    var same: Point = .init(7, 7);
    same.swap();
    try std.testing.expectEqual(Point{ .x = 7, .y = 7 }, same);
}

test "rotate turns by 90 degrees" {
    var p: Point = .init(3, 1);
    p.rotate();
    try std.testing.expectEqual(Point{ .x = -1, .y = 3 }, p);
    p.rotate();
    try std.testing.expectEqual(Point{ .x = -3, .y = -1 }, p);
    p.rotate();
    p.rotate();
    try std.testing.expectEqual(Point{ .x = 3, .y = 1 }, p);
}

test "scale rounds to the nearest integer" {
    const p: Point = .init(3, -5);
    try std.testing.expectEqual(Point{ .x = 5, .y = -8 }, p.scale(1.5));
    try std.testing.expectEqual(Point{ .x = 1, .y = -2 }, p.scale(0.4));
    try std.testing.expectEqual(Point.origin, p.scale(0));
}

test "mulInPlace multiplies by another matrix" {
    var m: Mat2 = .{ .a = 1, .b = 2, .c = 3, .d = 4 };
    const n: Mat2 = .{ .a = 0, .b = 1, .c = 1, .d = 0 };
    m.mulInPlace(&n);
    try std.testing.expectEqual(Mat2{ .a = 2, .b = 1, .c = 4, .d = 3 }, m);
    m.mulInPlace(&Mat2.identity);
    try std.testing.expectEqual(Mat2{ .a = 2, .b = 1, .c = 4, .d = 3 }, m);
}

test "mulInPlace squares a matrix that is its own operand" {
    var m: Mat2 = .{ .a = 1, .b = 2, .c = 3, .d = 4 };
    m.mulInPlace(&m);
    try std.testing.expectEqual(Mat2{ .a = 7, .b = 10, .c = 15, .d = 22 }, m);
    var fib: Mat2 = .{ .a = 1, .b = 1, .c = 1, .d = 0 };
    fib.mulInPlace(&fib);
    fib.mulInPlace(&fib);
    try std.testing.expectEqual(Mat2{ .a = 5, .b = 3, .c = 3, .d = 2 }, fib);
}

test "reverse4 reverses in place" {
    var bytes = [4]u8{ 1, 2, 3, 4 };
    solution.reverse4(&bytes);
    try std.testing.expectEqual([4]u8{ 4, 3, 2, 1 }, bytes);
    var word = "abcd".*;
    solution.reverse4(&word);
    try std.testing.expectEqualStrings("dcba", &word);
}

test "mean divides as floats" {
    try std.testing.expectEqual(@as(f64, 2.5), solution.mean(&.{ 1, 2, 3, 4 }));
    try std.testing.expectEqual(@as(f64, 7), solution.mean(&.{7}));
    try std.testing.expectEqual(@as(f64, 4294967295), solution.mean(&.{ 4294967295, 4294967295 }));
    try std.testing.expectApproxEqAbs(@as(f64, 1.0 / 3.0), solution.mean(&.{ 0, 0, 1 }), 1e-12);
}

test "Range has no default field values" {
    const info = @typeInfo(Range).@"struct";
    try std.testing.expectEqual(@as(usize, 2), info.field_names.len);
    try std.testing.expectEqualStrings("start", info.field_names[0]);
    try std.testing.expectEqualStrings("end", info.field_names[1]);
    for (info.field_attrs) |attrs| try std.testing.expectEqual(@as(?*const anyopaque, null), attrs.default_value_ptr);
}

test "Range decl literals keep start <= end" {
    const empty: Range = .empty;
    try std.testing.expectEqual(Range{ .start = 0, .end = 0 }, empty);
    try std.testing.expectEqual(@as(u32, 0), empty.len());
    const r: Range = .init(10, 4);
    try std.testing.expectEqual(Range{ .start = 4, .end = 10 }, r);
    try std.testing.expectEqual(@as(u32, 6), r.len());
    const s: Range = .init(4, 10);
    try std.testing.expectEqual(r, s);
    try std.testing.expectEqual(@as(u32, 0), Range.init(5, 5).len());
}
