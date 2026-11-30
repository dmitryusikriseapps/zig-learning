const std = @import("std");
const solution = @import("solution.zig");

test "maxOf picks the larger integer" {
    try std.testing.expectEqual(@as(i32, 2), solution.maxOf(i32, -3, 2));
    try std.testing.expectEqual(@as(u8, 255), solution.maxOf(u8, 255, 0));
    try std.testing.expectEqual(@as(i64, -1), solution.maxOf(i64, -1, -1));
}

test "maxOf picks the larger float" {
    try std.testing.expectEqual(@as(f64, -0.5), solution.maxOf(f64, -0.5, -1.5));
    try std.testing.expectEqual(@as(f32, 3.25), solution.maxOf(f32, 3.25, 3.0));
}

test "power raises to the exponent" {
    try std.testing.expectEqual(@as(i64, 8), solution.power(3, 2));
    try std.testing.expectEqual(@as(i64, -8), solution.power(3, -2));
    try std.testing.expectEqual(@as(i64, 59_049), solution.power(10, 3));
    try std.testing.expectEqual(@as(i64, -7), solution.power(1, -7));
}

test "power handles the zero exponent" {
    try std.testing.expectEqual(@as(i64, 1), solution.power(0, 5));
    try std.testing.expectEqual(@as(i64, 1), solution.power(0, 0));
}

test "power reaches large results" {
    try std.testing.expectEqual(@as(i64, 1 << 62), solution.power(62, 2));
}

test "bitMask sets the lowest bits" {
    try std.testing.expectEqual(@as(u8, 0b111), solution.bitMask(u8, 3));
    try std.testing.expectEqual(@as(u5, 0b1111), solution.bitMask(u5, 4));
    try std.testing.expectEqual(@as(u64, 0x7FFF_FFFF_FFFF_FFFF), solution.bitMask(u64, 63));
}

test "bitMask handles zero and full width" {
    try std.testing.expectEqual(@as(u8, 0), solution.bitMask(u8, 0));
    try std.testing.expectEqual(@as(u8, 0xFF), solution.bitMask(u8, 8));
    try std.testing.expectEqual(@as(u64, 0xFFFF_FFFF_FFFF_FFFF), solution.bitMask(u64, 64));
}

test "fill repeats the value" {
    try std.testing.expectEqual([3]u8{ 7, 7, 7 }, solution.fill(u8, 3, 7));
    try std.testing.expectEqual([4]f32{ 1.5, 1.5, 1.5, 1.5 }, solution.fill(f32, 4, 1.5));
    try std.testing.expectEqual([1]bool{true}, solution.fill(bool, 1, true));
}

test "fill returns an empty array for zero length" {
    try std.testing.expectEqual([0]i32{}, solution.fill(i32, 0, 9));
}

test "sumArray adds every element" {
    try std.testing.expectEqual(@as(i64, 6), solution.sumArray(3, .{ 1, 2, 3 }));
    try std.testing.expectEqual(@as(i64, -4), solution.sumArray(2, .{ -10, 6 }));
}

test "sumArray handles empty arrays and large values" {
    try std.testing.expectEqual(@as(i64, 0), solution.sumArray(0, .{}));
    try std.testing.expectEqual(@as(i64, 4_294_967_294), solution.sumArray(2, .{ 2_147_483_647, 2_147_483_647 }));
}
