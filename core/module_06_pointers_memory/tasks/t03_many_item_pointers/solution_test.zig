const std = @import("std");
const solution = @import("solution.zig");

test "sumMany sums the requested items" {
    const items = [_]u32{ 1, 2, 3, 4 };
    try std.testing.expectEqual(@as(u64, 10), solution.sumMany(&items, 4));
    try std.testing.expectEqual(@as(u64, 3), solution.sumMany(&items, 2));
}

test "sumMany does not overflow u32" {
    const items = [_]u32{ 0xFFFF_FFFF, 0xFFFF_FFFF };
    try std.testing.expectEqual(@as(u64, 0x1_FFFF_FFFE), solution.sumMany(&items, 2));
}

test "sumMany of zero items is zero" {
    const items = [_]u32{7};
    try std.testing.expectEqual(@as(u64, 0), solution.sumMany(&items, 0));
}

test "fillMany writes only the first len items" {
    var buffer = [_]u8{ 1, 2, 3, 4, 5 };
    solution.fillMany(&buffer, 3, 0xAA);
    try std.testing.expectEqualSlices(u8, &.{ 0xAA, 0xAA, 0xAA, 4, 5 }, &buffer);
}

test "fillMany starting in the middle" {
    var buffer = [_]u8{ 1, 2, 3, 4, 5 };
    const middle: [*]u8 = buffer[1..].ptr;
    solution.fillMany(middle, 2, 0);
    solution.fillMany(middle, 0, 9);
    try std.testing.expectEqualSlices(u8, &.{ 1, 0, 0, 4, 5 }, &buffer);
}

test "reverseMany reverses odd and even lengths" {
    var odd = [_]i32{ 1, 2, 3, 4, 5 };
    solution.reverseMany(&odd, 5);
    try std.testing.expectEqualSlices(i32, &.{ 5, 4, 3, 2, 1 }, &odd);
    var even = [_]i32{ 1, 2, 3, 4 };
    solution.reverseMany(&even, 4);
    try std.testing.expectEqualSlices(i32, &.{ 4, 3, 2, 1 }, &even);
}

test "reverseMany touches only the first len items" {
    var items = [_]i32{ 1, 2, 3, 4 };
    solution.reverseMany(&items, 2);
    try std.testing.expectEqualSlices(i32, &.{ 2, 1, 3, 4 }, &items);
    solution.reverseMany(&items, 1);
    solution.reverseMany(&items, 0);
    try std.testing.expectEqualSlices(i32, &.{ 2, 1, 3, 4 }, &items);
}

test "advance moves by whole items" {
    const items = [_]u16{ 10, 20, 30, 40 };
    const start: [*]const u16 = &items;
    try std.testing.expectEqual(@as(u16, 30), solution.advance(start, 2)[0]);
    try std.testing.expect(solution.advance(start, 3) == @as([*]const u16, items[3..].ptr));
    try std.testing.expect(solution.advance(start, 0) == start);
}

test "distance counts items, not bytes" {
    const items = [_]u16{ 10, 20, 30, 40 };
    const start: [*]const u16 = &items;
    try std.testing.expectEqual(@as(usize, 3), solution.distance(start, items[3..].ptr));
    try std.testing.expectEqual(@as(usize, 4), solution.distance(start, items[4..].ptr));
    try std.testing.expectEqual(@as(usize, 0), solution.distance(start, start));
}

test "toSlice attaches a length" {
    const text = "hello world";
    const slice = solution.toSlice(text, 5);
    try std.testing.expectEqualStrings("hello", slice);
    try std.testing.expect(slice.ptr == @as([*]const u8, text));
}

test "toSlice with zero length is empty" {
    const text = "abc";
    try std.testing.expectEqual(@as(usize, 0), solution.toSlice(text, 0).len);
}
