const std = @import("std");
const solution = @import("solution.zig");

fn isInside(slice: []const u8, buffer: []const u8) bool {
    const start = @intFromPtr(slice.ptr);
    const begin = @intFromPtr(buffer.ptr);
    return start >= begin and start + slice.len <= begin + buffer.len;
}

test "divMod stores both results" {
    var quotient: u32 = undefined;
    var remainder: u32 = undefined;
    solution.divMod(17, 5, &quotient, &remainder);
    try std.testing.expectEqual(@as(u32, 3), quotient);
    try std.testing.expectEqual(@as(u32, 2), remainder);
}

test "divMod with an exact and a smaller dividend" {
    var quotient: u32 = undefined;
    var remainder: u32 = undefined;
    solution.divMod(20, 5, &quotient, &remainder);
    try std.testing.expectEqual(@as(u32, 4), quotient);
    try std.testing.expectEqual(@as(u32, 0), remainder);
    solution.divMod(3, 0xFFFF_FFFF, &quotient, &remainder);
    try std.testing.expectEqual(@as(u32, 0), quotient);
    try std.testing.expectEqual(@as(u32, 3), remainder);
}

test "minMax finds both extremes" {
    var min: i32 = undefined;
    var max: i32 = undefined;
    try std.testing.expect(solution.minMax(&.{ 3, -7, 12, 0 }, &min, &max));
    try std.testing.expectEqual(@as(i32, -7), min);
    try std.testing.expectEqual(@as(i32, 12), max);
}

test "minMax with a single element" {
    var min: i32 = undefined;
    var max: i32 = undefined;
    try std.testing.expect(solution.minMax(&.{5}, &min, &max));
    try std.testing.expectEqual(@as(i32, 5), min);
    try std.testing.expectEqual(@as(i32, 5), max);
}

test "minMax leaves outputs unchanged for an empty slice" {
    var min: i32 = 111;
    var max: i32 = 222;
    try std.testing.expect(!solution.minMax(&.{}, &min, &max));
    try std.testing.expectEqual(@as(i32, 111), min);
    try std.testing.expectEqual(@as(i32, 222), max);
}

test "formatDecimal writes into the caller buffer" {
    var buffer: [10]u8 = undefined;
    const digits = solution.formatDecimal(12_045, &buffer);
    try std.testing.expectEqualStrings("12045", digits);
    try std.testing.expect(isInside(digits, &buffer));
}

test "formatDecimal handles zero and the largest u32" {
    var buffer: [10]u8 = undefined;
    try std.testing.expectEqualStrings("0", solution.formatDecimal(0, &buffer));
    const digits = solution.formatDecimal(4_294_967_295, &buffer);
    try std.testing.expectEqualStrings("4294967295", digits);
    try std.testing.expect(isInside(digits, &buffer));
}

test "longerOf returns the longer slice without copying" {
    const a = "hi";
    const b = "hello";
    const result = solution.longerOf(a, b);
    try std.testing.expect(result.ptr == b.ptr);
    try std.testing.expectEqual(b.len, result.len);
}

test "longerOf prefers the first slice on a tie" {
    const a = "abc";
    const b = "xyz";
    try std.testing.expect(solution.longerOf(a, b).ptr == a.ptr);
    try std.testing.expect(solution.longerOf("", "").len == 0);
}
