const std = @import("std");
const solution = @import("solution.zig");

test "sum adds the values" {
    try std.testing.expectEqual(@as(i64, 10), solution.sum(&.{ 1, 2, 3, 4 }));
    try std.testing.expectEqual(@as(i64, -5), solution.sum(&.{-5}));
}

test "sum of an empty slice is zero" {
    try std.testing.expectEqual(@as(i64, 0), solution.sum(&.{}));
}

test "sum does not overflow c_int" {
    const max = std.math.maxInt(c_int);
    try std.testing.expectEqual(@as(i64, 2 * @as(i64, max)), solution.sum(&.{ max, max }));
}

test "find returns a pointer into the slice" {
    var values = [_]c_int{ 4, 8, 15, 16, 23, 42 };
    const found = solution.find(&values, 16).?;
    try std.testing.expectEqual(&values[3], found);
    found.* = 99;
    try std.testing.expectEqual(@as(c_int, 99), values[3]);
}

test "find returns the first match or null" {
    var values = [_]c_int{ 7, 1, 7 };
    try std.testing.expectEqual(&values[0], solution.find(&values, 7).?);
    try std.testing.expectEqual(@as(?*c_int, null), solution.find(&values, 3));
    try std.testing.expectEqual(@as(?*c_int, null), solution.find(values[0..0], 7));
}

test "indexOf computes the index from the pointer" {
    var values = [_]c_int{ 4, 8, 15, 16, 23, 42 };
    try std.testing.expectEqual(@as(?usize, 0), solution.indexOf(&values, 4));
    try std.testing.expectEqual(@as(?usize, 5), solution.indexOf(&values, 42));
    try std.testing.expectEqual(@as(?usize, 2), solution.indexOf(values[1..], 16));
    try std.testing.expectEqual(@as(?usize, null), solution.indexOf(&values, 5));
}

test "maxIndex returns the first largest element" {
    try std.testing.expectEqual(@as(?usize, 2), solution.maxIndex(&.{ 3, 9, 12, -1, 12 }));
    try std.testing.expectEqual(@as(?usize, 0), solution.maxIndex(&.{-7}));
    try std.testing.expectEqual(@as(?usize, 1), solution.maxIndex(&.{ -9, -2, -5 }));
}

test "maxIndex of an empty slice is null" {
    try std.testing.expectEqual(@as(?usize, null), solution.maxIndex(&.{}));
}

test "fillRange writes through the slice" {
    var out: [5]c_int = undefined;
    solution.fillRange(&out, 10, -3);
    try std.testing.expectEqualSlices(c_int, &.{ 10, 7, 4, 1, -2 }, &out);
    solution.fillRange(out[1..3], 0, 1);
    try std.testing.expectEqualSlices(c_int, &.{ 10, 0, 1, 1, -2 }, &out);
    solution.fillRange(out[0..0], 5, 5);
    try std.testing.expectEqual(@as(c_int, 10), out[0]);
}

test "swap exchanges two values" {
    var a: c_int = 1;
    var b: c_int = -2;
    solution.swap(&a, &b);
    try std.testing.expectEqual(@as(c_int, -2), a);
    try std.testing.expectEqual(@as(c_int, 1), b);
    var values = [_]c_int{ 5, 6 };
    solution.swap(&values[0], &values[1]);
    try std.testing.expectEqualSlices(c_int, &.{ 6, 5 }, &values);
}

test "staticTable returns the C array as a slice" {
    const table = solution.staticTable();
    try std.testing.expectEqualSlices(c_int, &.{ 10, 20, 30, 40 }, table);
    try std.testing.expectEqual(table.ptr, solution.staticTable().ptr);
}
