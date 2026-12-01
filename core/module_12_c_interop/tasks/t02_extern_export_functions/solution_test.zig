const std = @import("std");
const solution = @import("solution.zig");

test "clamp keeps values inside the range" {
    try std.testing.expectEqual(@as(i32, 5), solution.clamp(5, 0, 10));
    try std.testing.expectEqual(@as(i32, 0), solution.clamp(-7, 0, 10));
    try std.testing.expectEqual(@as(i32, 10), solution.clamp(99, 0, 10));
    try std.testing.expectEqual(@as(i32, -3), solution.clamp(-3, -3, -3));
}

test "average of values" {
    try std.testing.expectEqual(@as(f64, 2.5), solution.average(&.{ 1.0, 2.0, 3.0, 4.0 }));
    try std.testing.expectEqual(@as(f64, -1.5), solution.average(&.{-1.5}));
}

test "average of no values is zero" {
    try std.testing.expectEqual(@as(f64, 0.0), solution.average(&.{}));
}

test "checksum hashes the bytes" {
    try std.testing.expectEqual(@as(u32, 0x811C9DC5), solution.checksum(""));
    try std.testing.expectEqual(@as(u32, 0xE40C292C), solution.checksum("a"));
    try std.testing.expectEqual(@as(u32, 0xBF9CF968), solution.checksum("foobar"));
}

test "checksum reads bytes above 127 as unsigned" {
    try std.testing.expectEqual(std.hash.Fnv1a_32.hash(&.{ 0xFF, 0x80, 0x00 }), solution.checksum(&.{ 0xFF, 0x80, 0x00 }));
}

test "sum3 passes variadic arguments" {
    try std.testing.expectEqual(@as(i32, 6), solution.sum3(1, 2, 3));
    try std.testing.expectEqual(@as(i32, -10), solution.sum3(-20, 4, 6));
    try std.testing.expectEqual(@as(i32, 0), solution.sum3(0, 0, 0));
}

test "formatPair writes into the buffer" {
    var buf: [32]u8 = undefined;
    const written = try solution.formatPair(&buf, "width", 640);
    try std.testing.expectEqualStrings("width=640", written);
    try std.testing.expectEqual(@as([*]u8, &buf), written.ptr);
    try std.testing.expectEqualStrings("x=-12", try solution.formatPair(&buf, "x", -12));
    try std.testing.expectEqualStrings("=0", try solution.formatPair(&buf, "", 0));
}

test "formatPair needs room for the terminating zero" {
    var exact: [4]u8 = undefined;
    var fits: [5]u8 = undefined;
    try std.testing.expectEqualStrings("a=12", try solution.formatPair(&fits, "a", 12));
    try std.testing.expectError(error.NoSpaceLeft, solution.formatPair(&exact, "a", 12));
    var empty: [0]u8 = .{};
    try std.testing.expectError(error.NoSpaceLeft, solution.formatPair(&empty, "a", 1));
}

test "zig_scale triples the value" {
    try std.testing.expectEqual(@as(c_int, 21), solution.zig_scale(7));
    try std.testing.expectEqual(@as(c_int, -9), solution.zig_scale(-3));
}

test "sumScaled lets C call the exported function" {
    try std.testing.expectEqual(@as(i64, 18), solution.sumScaled(&.{ 1, 2, 3 }));
    try std.testing.expectEqual(@as(i64, 0), solution.sumScaled(&.{}));
    try std.testing.expectEqual(@as(i64, 3 * (@as(i64, std.math.maxInt(c_int) / 3) * 2)), solution.sumScaled(&.{ std.math.maxInt(c_int) / 3, std.math.maxInt(c_int) / 3 }));
}
