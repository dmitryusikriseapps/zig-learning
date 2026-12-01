const std = @import("std");
const c = @import("c");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

test "join copies the C result into Zig memory" {
    const before = c.text_live_count();
    const joined = try solution.join(gpa, &.{ "alpha", "beta", "gamma" }, ',');
    defer gpa.free(joined);
    try std.testing.expectEqualStrings("alpha,beta,gamma", joined);
    try std.testing.expectEqual(before, c.text_live_count());
}

test "join handles one, empty and no words" {
    const one = try solution.join(gpa, &.{"solo"}, ' ');
    defer gpa.free(one);
    try std.testing.expectEqualStrings("solo", one);
    const empties = try solution.join(gpa, &.{ "", "" }, '-');
    defer gpa.free(empties);
    try std.testing.expectEqualStrings("-", empties);
    const none = try solution.join(gpa, &.{}, '-');
    defer gpa.free(none);
    try std.testing.expectEqualStrings("", none);
}

test "join accepts words that are not zero-terminated" {
    const text = "one two three";
    const joined = try solution.join(gpa, &.{ text[0..3], text[4..7] }, '+');
    defer gpa.free(joined);
    try std.testing.expectEqualStrings("one+two", joined);
}

fn joinAndFree(allocator: std.mem.Allocator, words: []const []const u8) !void {
    const joined = try solution.join(allocator, words, '/');
    allocator.free(joined);
}

test "join leaks nothing when allocations fail" {
    const before = c.text_live_count();
    const words: []const []const u8 = &.{ "usr", "local", "bin" };
    try std.testing.checkAllAllocationFailures(gpa, joinAndFree, .{words});
    try std.testing.expectEqual(before, c.text_live_count());
}

test "CText borrows the C string" {
    const before = c.text_live_count();
    var text = try solution.CText.repeat("ab", 3);
    try std.testing.expectEqualStrings("ababab", text.slice());
    try std.testing.expectEqual(before + 1, c.text_live_count());
    text.deinit();
    try std.testing.expectEqual(before, c.text_live_count());
}

test "CText repeat zero times is empty" {
    var text = try solution.CText.repeat("ab", 0);
    defer text.deinit();
    try std.testing.expectEqualStrings("", text.slice());
}

test "CText repeat reports C allocation failure" {
    const before = c.text_live_count();
    try std.testing.expectError(error.OutOfMemory, solution.CText.repeat("ab", std.math.maxInt(usize) / 2));
    try std.testing.expectEqual(before, c.text_live_count());
}

test "CText toOwned moves the bytes into Zig memory" {
    const before = c.text_live_count();
    var text = try solution.CText.repeat("xy", 2);
    const owned = try text.toOwned(gpa);
    defer gpa.free(owned);
    try std.testing.expectEqualStrings("xyxy", owned);
    try std.testing.expectEqual(before, c.text_live_count());
}

test "CText toOwned keeps the C string on failure" {
    const before = c.text_live_count();
    var text = try solution.CText.repeat("z", 5);
    try std.testing.expectError(error.OutOfMemory, text.toOwned(std.testing.failing_allocator));
    try std.testing.expectEqualStrings("zzzzz", text.slice());
    try std.testing.expectEqual(before + 1, c.text_live_count());
    text.deinit();
    try std.testing.expectEqual(before, c.text_live_count());
}

test "giveToC hands memory to C" {
    try std.testing.expectEqual(@as(usize, 5), try solution.giveToC("hello"));
    try std.testing.expectEqual(@as(usize, 0), try solution.giveToC(""));
}

test "giveToC stops at an embedded zero" {
    try std.testing.expectEqual(@as(usize, 2), try solution.giveToC("hi\x00there"));
}
