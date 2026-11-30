const std = @import("std");
const solution = @import("solution.zig");

test "midpoint of small values" {
    try std.testing.expectEqual(@as(u8, 5), solution.midpoint(u8, 2, 8));
    try std.testing.expectEqual(@as(u8, 5), solution.midpoint(u8, 8, 3));
    try std.testing.expectEqual(@as(u32, 7), solution.midpoint(u32, 7, 7));
    try std.testing.expectEqual(@as(usize, 0), solution.midpoint(usize, 0, 1));
}

test "midpoint does not overflow" {
    try std.testing.expectEqual(@as(u8, 254), solution.midpoint(u8, 255, 253));
    try std.testing.expectEqual(@as(u8, 255), solution.midpoint(u8, 255, 255));
    try std.testing.expectEqual(@as(u64, 18_446_744_073_709_551_614), solution.midpoint(u64, 18_446_744_073_709_551_615, 18_446_744_073_709_551_614));
    try std.testing.expectEqual(@as(u16, 32_767), solution.midpoint(u16, 0, 65_535));
}

test "average of f64 values" {
    try std.testing.expectEqual(@as(f64, 2), solution.average(f64, &.{ 1, 2, 3 }));
    try std.testing.expectEqual(@as(f64, -0.25), solution.average(f64, &.{ 0.5, -1 }));
}

test "average of f32 values" {
    try std.testing.expectApproxEqAbs(@as(f32, 1.0 / 3.0), solution.average(f32, &.{ 0, 0, 1 }), 1e-6);
    try std.testing.expectEqual(@as(f32, 4.5), solution.average(f32, &.{4.5}));
}

test "average of an empty slice is zero" {
    try std.testing.expectEqual(@as(f64, 0), solution.average(f64, &.{}));
    try std.testing.expectEqual(@as(f32, 0), solution.average(f32, &.{}));
}

test "wrapIndex wraps around the size" {
    try std.testing.expectEqual(@as(usize, 3), solution.wrapIndex(8, 3));
    try std.testing.expectEqual(@as(usize, 0), solution.wrapIndex(8, 8));
    try std.testing.expectEqual(@as(usize, 1), solution.wrapIndex(8, 17));
    try std.testing.expectEqual(@as(usize, 1023), solution.wrapIndex(1024, 18_446_744_073_709_551_615));
}

test "wrapIndex with size one is always zero" {
    try std.testing.expectEqual(@as(usize, 0), solution.wrapIndex(1, 0));
    try std.testing.expectEqual(@as(usize, 0), solution.wrapIndex(1, 12_345));
}

test "divideBy divides by the comptime divisor" {
    try std.testing.expectEqual(@as(u32, 3), solution.divideBy(3, 10));
    try std.testing.expectEqual(@as(u32, 0), solution.divideBy(7, 6));
    try std.testing.expectEqual(@as(u32, 4_294_967_295), solution.divideBy(1, 4_294_967_295));
    try std.testing.expectEqual(@as(u32, 1), solution.divideBy(4_294_967_295, 4_294_967_295));
}
