const std = @import("std");
const solution = @import("solution.zig");

test "cStringLength counts bytes before the terminator" {
    try std.testing.expectEqual(@as(usize, 5), solution.cStringLength("hello"));
    try std.testing.expectEqual(@as(usize, 0), solution.cStringLength(""));
}

test "cStringLength stops at the first zero" {
    const bytes = [_:0]u8{ 'a', 'b', 0, 'c' };
    try std.testing.expectEqual(@as(usize, 2), solution.cStringLength(&bytes));
}

test "toSlice keeps the bytes and the terminator" {
    const ptr: [*:0]const u8 = "zig";
    const slice = solution.toSlice(ptr);
    try std.testing.expectEqualStrings("zig", slice);
    try std.testing.expectEqual(@as(u8, 0), slice[slice.len]);
    try std.testing.expectEqual(ptr, slice.ptr);
}

test "toSlice of an empty string is empty" {
    try std.testing.expectEqual(@as(usize, 0), solution.toSlice("").len);
}

test "totalLength sums all strings" {
    const strings = [_][*:0]const u8{ "one", "", "three" };
    try std.testing.expectEqual(@as(usize, 8), solution.totalLength(&strings));
}

test "totalLength of no strings is zero" {
    try std.testing.expectEqual(@as(usize, 0), solution.totalLength(&.{}));
}

test "beforeTerminator cuts at the first zero" {
    const buffer = [_]u8{ 'a', 'b', 0, 'c', 0 };
    try std.testing.expectEqualStrings("ab", solution.beforeTerminator(&buffer));
    try std.testing.expectEqualStrings("", solution.beforeTerminator(&.{ 0, 'x' }));
}

test "beforeTerminator returns everything without a zero" {
    try std.testing.expectEqualStrings("abc", solution.beforeTerminator("abc"));
    try std.testing.expectEqualStrings("", solution.beforeTerminator(""));
}

test "copyZ copies and terminates" {
    var out: [8]u8 = @splat(0xAA);
    const copy = try solution.copyZ("zig", &out);
    try std.testing.expectEqualStrings("zig", copy);
    try std.testing.expectEqual(@as(u8, 0), copy[copy.len]);
    try std.testing.expectEqual(@as([*]u8, &out), copy.ptr);
    try std.testing.expectEqualSlices(u8, &.{ 'z', 'i', 'g', 0, 0xAA }, out[0..5]);
}

test "copyZ fits exactly" {
    var out: [4]u8 = undefined;
    const copy = try solution.copyZ("abc", &out);
    try std.testing.expectEqualStrings("abc", copy);
    try std.testing.expectEqual(@as(u8, 0), out[3]);
}

test "copyZ copies an empty string" {
    var out: [1]u8 = .{0xAA};
    const copy = try solution.copyZ("", &out);
    try std.testing.expectEqual(@as(usize, 0), copy.len);
    try std.testing.expectEqual(@as(u8, 0), out[0]);
}

test "copyZ returns NoSpaceLeft without a byte for the terminator" {
    var out: [3]u8 = @splat(0xAA);
    try std.testing.expectError(error.NoSpaceLeft, solution.copyZ("abc", &out));
    try std.testing.expectEqualSlices(u8, &.{ 0xAA, 0xAA, 0xAA }, &out);
    var empty: [0]u8 = .{};
    try std.testing.expectError(error.NoSpaceLeft, solution.copyZ("", &empty));
}
