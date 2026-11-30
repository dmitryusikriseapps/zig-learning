const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

test "countWords counts each word" {
    var counts = try solution.countWords(gpa, "the cat and the hat and the bat");
    defer counts.deinit(gpa);
    try std.testing.expectEqual(@as(u32, 5), counts.count());
    try std.testing.expectEqual(@as(?u32, 3), counts.get("the"));
    try std.testing.expectEqual(@as(?u32, 2), counts.get("and"));
    try std.testing.expectEqual(@as(?u32, 1), counts.get("cat"));
    try std.testing.expectEqual(@as(?u32, null), counts.get("dog"));
}

test "countWords is case-sensitive and skips repeated spaces" {
    var counts = try solution.countWords(gpa, "  Zig zig  ZIG zig ");
    defer counts.deinit(gpa);
    try std.testing.expectEqual(@as(u32, 3), counts.count());
    try std.testing.expectEqual(@as(?u32, 2), counts.get("zig"));
    try std.testing.expectEqual(@as(?u32, 1), counts.get("Zig"));
}

test "countWords keys point into the text" {
    const text = "alpha beta alpha";
    var counts = try solution.countWords(gpa, text);
    defer counts.deinit(gpa);
    var keys = counts.keyIterator();
    while (keys.next()) |key| {
        const start = @intFromPtr(text.ptr);
        try std.testing.expect(@intFromPtr(key.ptr) >= start and @intFromPtr(key.ptr) < start + text.len);
    }
}

test "countWords of blank text is empty" {
    var counts = try solution.countWords(gpa, "   ");
    defer counts.deinit(gpa);
    try std.testing.expectEqual(@as(u32, 0), counts.count());
}

test "countWords reports allocation failure" {
    try std.testing.expectError(error.OutOfMemory, solution.countWords(std.testing.failing_allocator, "a b"));
}

test "countWordsOwned ignores case" {
    var counts = try solution.countWordsOwned(gpa, "Zig zig ZIG Rust");
    defer solution.freeOwned(gpa, &counts);
    try std.testing.expectEqual(@as(u32, 2), counts.count());
    try std.testing.expectEqual(@as(?u32, 3), counts.get("zig"));
    try std.testing.expectEqual(@as(?u32, 1), counts.get("rust"));
    try std.testing.expectEqual(@as(?u32, null), counts.get("Zig"));
}

test "countWordsOwned keys outlive the text" {
    var buffer = [_]u8{ 'a', 'b', ' ', 'a', 'b' };
    var counts = try solution.countWordsOwned(gpa, &buffer);
    defer solution.freeOwned(gpa, &counts);
    @memset(&buffer, 'x');
    try std.testing.expectEqual(@as(?u32, 2), counts.get("ab"));
}

test "countWordsOwned of empty text is empty" {
    var counts = try solution.countWordsOwned(gpa, "");
    defer solution.freeOwned(gpa, &counts);
    try std.testing.expectEqual(@as(u32, 0), counts.count());
}

test "countWordsOwned leaks nothing when an allocation fails" {
    var fail_index: usize = 0;
    while (fail_index < 6) : (fail_index += 1) {
        var failing = std.testing.FailingAllocator.init(gpa, .{ .fail_index = fail_index });
        const result = solution.countWordsOwned(failing.allocator(), "One two ONE three");
        if (result) |counts| {
            var owned = counts;
            solution.freeOwned(failing.allocator(), &owned);
        } else |err| {
            try std.testing.expectEqual(error.OutOfMemory, err);
        }
        try std.testing.expectEqual(failing.allocated_bytes, failing.freed_bytes);
    }
}

test "mostFrequent picks the highest count" {
    var counts = try solution.countWords(gpa, "b a b c b a");
    defer counts.deinit(gpa);
    try std.testing.expectEqualStrings("b", solution.mostFrequent(&counts).?);
}

test "mostFrequent breaks ties lexicographically" {
    var counts = try solution.countWords(gpa, "pear apple fig pear apple fig");
    defer counts.deinit(gpa);
    try std.testing.expectEqualStrings("apple", solution.mostFrequent(&counts).?);
}

test "mostFrequent of empty counts is null" {
    var counts = try solution.countWords(gpa, "");
    defer counts.deinit(gpa);
    try std.testing.expectEqual(@as(?[]const u8, null), solution.mostFrequent(&counts));
}
