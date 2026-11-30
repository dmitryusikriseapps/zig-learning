const std = @import("std");
const solution = @import("solution.zig");

const Color = enum { red, green, blue };

test "largest works for several types" {
    try std.testing.expectEqual(@as(u8, 9), solution.largest(@as(u8, 3), 9));
    try std.testing.expectEqual(@as(i64, -2), solution.largest(@as(i64, -2), -7));
    try std.testing.expectEqual(@as(f32, 2.5), solution.largest(@as(f32, 2.5), 2.25));
}

test "largest returns the shared value when equal" {
    try std.testing.expectEqual(@as(u16, 4), solution.largest(@as(u16, 4), 4));
}

test "clampTo keeps values inside the range" {
    try std.testing.expectEqual(@as(i32, 5), solution.clampTo(@as(i32, 5), 0, 10));
    try std.testing.expectEqual(@as(f64, 0.25), solution.clampTo(@as(f64, 0.25), 0, 1));
}

test "clampTo limits values outside the range" {
    try std.testing.expectEqual(@as(i32, 10), solution.clampTo(@as(i32, 15), 0, 10));
    try std.testing.expectEqual(@as(i32, 0), solution.clampTo(@as(i32, -15), 0, 10));
    try std.testing.expectEqual(@as(f64, 1), solution.clampTo(@as(f64, 1.5), 0, 1));
    try std.testing.expectEqual(@as(u8, 3), solution.clampTo(@as(u8, 200), 3, 3));
}

test "swap exchanges integers" {
    var a: i32 = 1;
    var b: i32 = 2;
    solution.swap(&a, &b);
    try std.testing.expectEqual(@as(i32, 2), a);
    try std.testing.expectEqual(@as(i32, 1), b);
}

test "swap exchanges arrays" {
    var a = [2]u8{ 'a', 'b' };
    var b = [2]u8{ 'c', 'd' };
    solution.swap(&a, &b);
    try std.testing.expectEqualStrings("cd", &a);
    try std.testing.expectEqualStrings("ab", &b);
}

test "total sums arrays of different element types" {
    try std.testing.expectEqual(@as(i64, 6), solution.total([_]u8{ 1, 2, 3 }));
    try std.testing.expectEqual(@as(i64, -5), solution.total([_]i16{ -10, 5 }));
}

test "total sums slices and pointers to arrays" {
    const values = [_]u64{ 1_000_000_000_000, 2 };
    try std.testing.expectEqual(@as(i64, 1_000_000_000_002), solution.total(&values));
    const slice: []const i32 = &.{ 2_147_483_647, 2_147_483_647, 2 };
    try std.testing.expectEqual(@as(i64, 4_294_967_296), solution.total(slice));
}

test "total of an empty input is zero" {
    const empty: []const i32 = &.{};
    try std.testing.expectEqual(@as(i64, 0), solution.total(empty));
}

test "countMatches counts integers" {
    try std.testing.expectEqual(@as(usize, 2), solution.countMatches([_]u8{ 1, 2, 1 }, @as(u8, 1)));
    try std.testing.expectEqual(@as(usize, 0), solution.countMatches([_]u8{ 1, 2, 1 }, @as(u8, 3)));
}

test "countMatches counts enums and bools" {
    const colors = [_]Color{ .red, .blue, .red, .red };
    try std.testing.expectEqual(@as(usize, 3), solution.countMatches(&colors, Color.red));
    const flags: []const bool = &.{ true, false, true };
    try std.testing.expectEqual(@as(usize, 1), solution.countMatches(flags, false));
}

test "countMatches of an empty input is zero" {
    const empty: []const u8 = &.{};
    try std.testing.expectEqual(@as(usize, 0), solution.countMatches(empty, @as(u8, 0)));
}
