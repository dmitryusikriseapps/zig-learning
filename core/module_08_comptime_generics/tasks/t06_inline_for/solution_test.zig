const std = @import("std");
const solution = @import("solution.zig");

fn double(x: i32) i32 {
    return x * 2;
}

fn increment(x: i32) i32 {
    return x + 1;
}

fn negate(x: i32) i32 {
    return -x;
}

test "smallestSignedBits picks the narrowest type" {
    try std.testing.expectEqual(@as(u7, 8), solution.smallestSignedBits(0));
    try std.testing.expectEqual(@as(u7, 8), solution.smallestSignedBits(127));
    try std.testing.expectEqual(@as(u7, 8), solution.smallestSignedBits(-128));
    try std.testing.expectEqual(@as(u7, 16), solution.smallestSignedBits(128));
    try std.testing.expectEqual(@as(u7, 16), solution.smallestSignedBits(-129));
}

test "smallestSignedBits handles wide values" {
    try std.testing.expectEqual(@as(u7, 32), solution.smallestSignedBits(32_768));
    try std.testing.expectEqual(@as(u7, 32), solution.smallestSignedBits(-2_147_483_648));
    try std.testing.expectEqual(@as(u7, 64), solution.smallestSignedBits(2_147_483_648));
    try std.testing.expectEqual(@as(u7, 64), solution.smallestSignedBits(-9_223_372_036_854_775_808));
}

test "maxOfAll finds the maximum of mixed integer types" {
    try std.testing.expectEqual(@as(i64, 300), solution.maxOfAll(.{ @as(u8, 200), @as(i16, 300), @as(i32, -5) }));
    try std.testing.expectEqual(@as(i64, -1), solution.maxOfAll(.{ @as(i8, -1), @as(i64, -9) }));
}

test "maxOfAll handles a single element and large values" {
    try std.testing.expectEqual(@as(i64, 42), solution.maxOfAll(.{@as(u32, 42)}));
    try std.testing.expectEqual(@as(i64, 4_294_967_295), solution.maxOfAll(.{ @as(u32, 4_294_967_295), @as(i64, -9_223_372_036_854_775_808) }));
}

test "compose applies functions in order" {
    try std.testing.expectEqual(@as(i32, 7), solution.compose(.{ double, increment }, 3));
    try std.testing.expectEqual(@as(i32, 8), solution.compose(.{ increment, double }, 3));
    try std.testing.expectEqual(@as(i32, -8), solution.compose(.{ increment, double, negate }, 3));
}

test "compose with no functions returns the input" {
    try std.testing.expectEqual(@as(i32, 5), solution.compose(.{}, 5));
}

test "concatAll joins literals and slices" {
    var buffer: [32]u8 = undefined;
    const name: []const u8 = "zig";
    const result = try solution.concatAll(&buffer, .{ "hello, ", name, "!" });
    try std.testing.expectEqualStrings("hello, zig!", result);
}

test "concatAll fills the buffer exactly" {
    var buffer: [4]u8 = undefined;
    try std.testing.expectEqualStrings("abcd", try solution.concatAll(&buffer, .{ "ab", "cd" }));
}

test "concatAll with no parts returns an empty slice" {
    var buffer: [4]u8 = undefined;
    try std.testing.expectEqualStrings("", try solution.concatAll(&buffer, .{}));
}

test "concatAll returns NoSpaceLeft when parts do not fit" {
    var buffer: [4]u8 = undefined;
    try std.testing.expectError(error.NoSpaceLeft, solution.concatAll(&buffer, .{ "abc", "de" }));
    var empty: [0]u8 = undefined;
    try std.testing.expectError(error.NoSpaceLeft, solution.concatAll(&empty, .{"x"}));
}
