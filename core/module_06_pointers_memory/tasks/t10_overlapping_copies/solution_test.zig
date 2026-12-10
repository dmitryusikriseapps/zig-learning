const std = @import("std");
const solution = @import("solution.zig");

test "insertAt shifts the tail right" {
    var buffer: [10]u8 = undefined;
    @memcpy(buffer[0..5], "hello");
    const len = try solution.insertAt(&buffer, 5, 1, "XYZ");
    try std.testing.expectEqual(@as(usize, 8), len);
    try std.testing.expectEqualStrings("hXYZello", buffer[0..len]);
}

test "insertAt shifts a tail longer than the inserted bytes" {
    var buffer: [16]u8 = undefined;
    @memcpy(buffer[0..10], "0123456789");
    const len = try solution.insertAt(&buffer, 10, 2, "ab");
    try std.testing.expectEqualStrings("01ab23456789", buffer[0..len]);
}

test "insertAt at the start and at the end" {
    var buffer: [8]u8 = undefined;
    @memcpy(buffer[0..3], "abc");
    var len = try solution.insertAt(&buffer, 3, 0, ">");
    try std.testing.expectEqualStrings(">abc", buffer[0..len]);
    len = try solution.insertAt(&buffer, len, len, "<");
    try std.testing.expectEqualStrings(">abc<", buffer[0..len]);
    len = try solution.insertAt(&buffer, len, 2, "");
    try std.testing.expectEqualStrings(">abc<", buffer[0..len]);
}

test "insertAt into an empty buffer" {
    var buffer: [4]u8 = undefined;
    const len = try solution.insertAt(&buffer, 0, 0, "wxyz");
    try std.testing.expectEqualStrings("wxyz", buffer[0..len]);
}

test "insertAt fills the buffer exactly" {
    var buffer: [6]u8 = .{ 'a', 'b', 'c', 'd', '.', '.' };
    const len = try solution.insertAt(&buffer, 4, 1, "--");
    try std.testing.expectEqualStrings("a--bcd", buffer[0..len]);
}

test "insertAt returns NoSpace and leaves the buffer unchanged" {
    var buffer: [6]u8 = .{ 'a', 'b', 'c', 'd', '.', '.' };
    try std.testing.expectError(error.NoSpace, solution.insertAt(&buffer, 4, 1, "xyz"));
    try std.testing.expectEqualStrings("abcd..", &buffer);
    var empty: [0]u8 = .{};
    try std.testing.expectError(error.NoSpace, solution.insertAt(&empty, 0, 0, "a"));
}

test "insertAt leaves bytes past the new length unchanged" {
    var buffer: [8]u8 = .{ 'a', 'b', 'c', '.', '.', '.', '.', '.' };
    const len = try solution.insertAt(&buffer, 3, 1, "XY");
    try std.testing.expectEqual(@as(usize, 5), len);
    try std.testing.expectEqualStrings("aXYbc...", &buffer);
}

test "removeRange shifts the tail left" {
    var buffer: [10]u8 = undefined;
    @memcpy(buffer[0..10], "0123456789");
    const len = solution.removeRange(&buffer, 10, 2, 3);
    try std.testing.expectEqual(@as(usize, 7), len);
    try std.testing.expectEqualStrings("0156789", buffer[0..len]);
}

test "removeRange with a tail longer than the removed range" {
    var buffer: [10]u8 = undefined;
    @memcpy(buffer[0..10], "0123456789");
    const len = solution.removeRange(&buffer, 10, 0, 1);
    try std.testing.expectEqualStrings("123456789", buffer[0..len]);
}

test "removeRange at the end, of nothing and of everything" {
    var buffer: [8]u8 = undefined;
    @memcpy(buffer[0..6], "abcdef");
    var len = solution.removeRange(&buffer, 6, 4, 2);
    try std.testing.expectEqualStrings("abcd", buffer[0..len]);
    len = solution.removeRange(&buffer, len, 1, 0);
    try std.testing.expectEqualStrings("abcd", buffer[0..len]);
    len = solution.removeRange(&buffer, len, 0, len);
    try std.testing.expectEqual(@as(usize, 0), len);
}

test "removeRange ignores bytes past len" {
    var buffer: [8]u8 = .{ 'a', 'b', 'c', 'd', 'x', 'x', 'x', 'x' };
    const len = solution.removeRange(&buffer, 4, 1, 1);
    try std.testing.expectEqualStrings("acd", buffer[0..len]);
    try std.testing.expectEqualStrings("xxx", buffer[5..8]);
}

test "moveWithin moves right over an overlapping range" {
    var items = [_]i32{ 1, 2, 3, 4, 5, 6, 7, 8 };
    solution.moveWithin(&items, 0, 2, 5);
    try std.testing.expectEqualSlices(i32, &.{ 1, 2, 1, 2, 3, 4, 5, 8 }, &items);
}

test "moveWithin moves left over an overlapping range" {
    var items = [_]i32{ 1, 2, 3, 4, 5, 6, 7, 8 };
    solution.moveWithin(&items, 3, 1, 5);
    try std.testing.expectEqualSlices(i32, &.{ 1, 4, 5, 6, 7, 8, 7, 8 }, &items);
}

test "moveWithin by one item in both directions" {
    var items = [_]i32{ -1, -2, -3, -4 };
    solution.moveWithin(&items, 0, 1, 3);
    try std.testing.expectEqualSlices(i32, &.{ -1, -1, -2, -3 }, &items);
    solution.moveWithin(&items, 1, 0, 3);
    try std.testing.expectEqualSlices(i32, &.{ -1, -2, -3, -3 }, &items);
}

test "moveWithin without overlap, onto itself and of nothing" {
    var items = [_]i32{ 1, 2, 3, 4, 5, 6 };
    solution.moveWithin(&items, 0, 4, 2);
    try std.testing.expectEqualSlices(i32, &.{ 1, 2, 3, 4, 1, 2 }, &items);
    solution.moveWithin(&items, 1, 1, 4);
    try std.testing.expectEqualSlices(i32, &.{ 1, 2, 3, 4, 1, 2 }, &items);
    solution.moveWithin(&items, 5, 0, 0);
    solution.moveWithin(&items, 6, 6, 0);
    try std.testing.expectEqualSlices(i32, &.{ 1, 2, 3, 4, 1, 2 }, &items);
}

test "rotateRight wraps the tail to the front" {
    var items = [_]u8{ 'a', 'b', 'c', 'd', 'e', 'f' };
    var scratch: [6]u8 = undefined;
    solution.rotateRight(&items, 2, &scratch);
    try std.testing.expectEqualStrings("efabcd", &items);
    solution.rotateRight(&items, 1, &scratch);
    try std.testing.expectEqualStrings("defabc", &items);
}

test "rotateRight by more than half the length" {
    var items = [_]u8{ '0', '1', '2', '3', '4', '5', '6' };
    var scratch: [5]u8 = undefined;
    solution.rotateRight(&items, 5, &scratch);
    try std.testing.expectEqualStrings("2345601", &items);
}

test "rotateRight reduces the amount modulo the length" {
    var items = [_]u8{ 'a', 'b', 'c', 'd' };
    var scratch: [1]u8 = undefined;
    solution.rotateRight(&items, 9, &scratch);
    try std.testing.expectEqualStrings("dabc", &items);
    solution.rotateRight(&items, 4, scratch[0..0]);
    try std.testing.expectEqualStrings("dabc", &items);
    solution.rotateRight(&items, 0, scratch[0..0]);
    try std.testing.expectEqualStrings("dabc", &items);
}

test "rotateRight of an empty or single-item slice does nothing" {
    var empty: [0]u8 = .{};
    solution.rotateRight(&empty, 3, &.{});
    var one = [_]u8{'x'};
    solution.rotateRight(&one, 5, &.{});
    try std.testing.expectEqualStrings("x", &one);
}

fn expectLayout(gap: *const solution.GapBuffer, before: []const u8, after: []const u8) !void {
    try std.testing.expectEqualStrings(before, gap.storage[0..gap.gap_start]);
    try std.testing.expectEqualStrings(after, gap.storage[gap.gap_end..]);
}

test "GapBuffer.init starts empty with the whole storage as the gap" {
    var storage: [8]u8 = undefined;
    const gap = solution.GapBuffer.init(&storage);
    try std.testing.expect(gap.storage.ptr == @as([*]u8, &storage));
    try std.testing.expectEqual(@as(usize, 8), gap.storage.len);
    try std.testing.expectEqual(@as(usize, 0), gap.gap_start);
    try std.testing.expectEqual(@as(usize, 8), gap.gap_end);
    try std.testing.expectEqual(@as(usize, 0), gap.len());
}

test "GapBuffer.insert writes at the cursor" {
    var storage: [8]u8 = undefined;
    var gap = solution.GapBuffer.init(&storage);
    try gap.insert("abc");
    try gap.insert("");
    try gap.insert("de");
    try std.testing.expectEqual(@as(usize, 5), gap.len());
    try expectLayout(&gap, "abcde", "");
    var out: [8]u8 = undefined;
    try std.testing.expectEqualStrings("abcde", gap.copyText(&out));
}

test "GapBuffer.insert returns NoSpace and changes nothing" {
    var storage: [4]u8 = undefined;
    var gap = solution.GapBuffer.init(&storage);
    try gap.insert("abc");
    try std.testing.expectError(error.NoSpace, gap.insert("de"));
    try expectLayout(&gap, "abc", "");
    try gap.insert("d");
    try std.testing.expectError(error.NoSpace, gap.insert("e"));
    try std.testing.expectEqual(@as(usize, 4), gap.len());
}

test "GapBuffer.moveCursor left moves text behind the gap" {
    var storage: [10]u8 = undefined;
    var gap = solution.GapBuffer.init(&storage);
    try gap.insert("abcdefgh");
    gap.moveCursor(1);
    try expectLayout(&gap, "a", "bcdefgh");
    try std.testing.expectEqual(@as(usize, 1), gap.gap_start);
    try std.testing.expectEqual(@as(usize, 3), gap.gap_end);
    try std.testing.expectEqual(@as(usize, 8), gap.len());
}

test "GapBuffer.moveCursor right moves text before the gap" {
    var storage: [10]u8 = undefined;
    var gap = solution.GapBuffer.init(&storage);
    try gap.insert("abcdefgh");
    gap.moveCursor(0);
    try expectLayout(&gap, "", "abcdefgh");
    gap.moveCursor(7);
    try expectLayout(&gap, "abcdefg", "h");
    gap.moveCursor(8);
    try expectLayout(&gap, "abcdefgh", "");
    gap.moveCursor(8);
    try expectLayout(&gap, "abcdefgh", "");
}

test "GapBuffer edits in the middle" {
    var storage: [12]u8 = undefined;
    var gap = solution.GapBuffer.init(&storage);
    try gap.insert("hello world");
    gap.moveCursor(5);
    try gap.insert(",");
    try expectLayout(&gap, "hello,", " world");
    try std.testing.expectError(error.NoSpace, gap.insert("!!"));
    gap.moveCursor(12);
    try std.testing.expectEqual(@as(usize, 1), gap.deleteBefore(1));
    try gap.insert("D");
    var out: [12]u8 = undefined;
    try std.testing.expectEqualStrings("hello, worlD", gap.copyText(&out));
}

test "GapBuffer.deleteBefore deletes at most the bytes before the cursor" {
    var storage: [8]u8 = undefined;
    var gap = solution.GapBuffer.init(&storage);
    try gap.insert("abcdef");
    gap.moveCursor(4);
    try std.testing.expectEqual(@as(usize, 2), gap.deleteBefore(2));
    try expectLayout(&gap, "ab", "ef");
    try std.testing.expectEqual(@as(usize, 0), gap.deleteBefore(0));
    try std.testing.expectEqual(@as(usize, 2), gap.deleteBefore(5));
    try expectLayout(&gap, "", "ef");
    try std.testing.expectEqual(@as(usize, 0), gap.deleteBefore(1));
    try std.testing.expectEqual(@as(usize, 2), gap.len());
}

test "GapBuffer.copyText joins both sides of the gap" {
    var storage: [8]u8 = undefined;
    var gap = solution.GapBuffer.init(&storage);
    try gap.insert("abcdef");
    gap.moveCursor(2);
    var out: [10]u8 = @splat('.');
    const text = gap.copyText(&out);
    try std.testing.expectEqualStrings("abcdef", text);
    try std.testing.expect(text.ptr == @as([*]u8, &out));
    try std.testing.expectEqualStrings("....", out[6..]);
    var empty_storage: [0]u8 = .{};
    const empty = solution.GapBuffer.init(&empty_storage);
    try std.testing.expectEqual(@as(usize, 0), empty.copyText(&out).len);
}

test "GapBuffer with zero capacity" {
    var storage: [0]u8 = .{};
    var gap = solution.GapBuffer.init(&storage);
    try gap.insert("");
    try std.testing.expectError(error.NoSpace, gap.insert("a"));
    gap.moveCursor(0);
    try std.testing.expectEqual(@as(usize, 0), gap.deleteBefore(3));
    try std.testing.expectEqual(@as(usize, 0), gap.len());
}
