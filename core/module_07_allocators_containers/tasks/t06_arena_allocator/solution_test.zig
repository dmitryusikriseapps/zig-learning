const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

fn expectLines(expected: []const []const u8, document: *const solution.Document) !void {
    try std.testing.expectEqual(expected.len, document.lines.len);
    for (expected, document.lines) |want, got| try std.testing.expectEqualStrings(want, got);
}

test "init splits text into lines" {
    var document = try solution.Document.init(gpa, "first\nsecond\n\nfourth");
    defer document.deinit();
    try expectLines(&.{ "first", "second", "", "fourth" }, &document);
}

test "init ignores one trailing newline" {
    var document = try solution.Document.init(gpa, "a\nb\n");
    defer document.deinit();
    try expectLines(&.{ "a", "b" }, &document);
}

test "init removes carriage returns" {
    var document = try solution.Document.init(gpa, "a\r\nb\r\r\n\r\n");
    defer document.deinit();
    try expectLines(&.{ "a", "b\r", "" }, &document);
}

test "init of empty text has no lines" {
    var document = try solution.Document.init(gpa, "");
    defer document.deinit();
    try std.testing.expectEqual(@as(usize, 0), document.lines.len);
}

test "init copies the text" {
    var buffer = [_]u8{ 'x', '\n', 'y' };
    var document = try solution.Document.init(gpa, &buffer);
    defer document.deinit();
    @memset(&buffer, '-');
    try expectLines(&.{ "x", "y" }, &document);
}

test "init reports allocation failure" {
    try std.testing.expectError(error.OutOfMemory, solution.Document.init(std.testing.failing_allocator, "one\ntwo"));
}

test "init leaks nothing when an allocation fails" {
    var fail_index: usize = 0;
    while (fail_index < 4) : (fail_index += 1) {
        var failing = std.testing.FailingAllocator.init(gpa, .{ .fail_index = fail_index });
        if (solution.Document.init(failing.allocator(), "one\ntwo\nthree")) |document| {
            var owned = document;
            owned.deinit();
        } else |err| {
            try std.testing.expectEqual(error.OutOfMemory, err);
        }
        try std.testing.expectEqual(failing.allocated_bytes, failing.freed_bytes);
    }
}

test "longestLine returns the first longest line" {
    var document = try solution.Document.init(gpa, "ab\nabcd\nabc\nwxyz");
    defer document.deinit();
    try std.testing.expectEqualStrings("abcd", document.longestLine().?);
}

test "longestLine of an empty document is null" {
    var document = try solution.Document.init(gpa, "");
    defer document.deinit();
    try std.testing.expectEqual(@as(?[]const u8, null), document.longestLine());
}

test "appendLine adds copied lines" {
    var document = try solution.Document.init(gpa, "one");
    defer document.deinit();
    var line = [_]u8{ 't', 'w', 'o' };
    try document.appendLine(&line);
    try document.appendLine("three!");
    line[0] = '-';
    try expectLines(&.{ "one", "two", "three!" }, &document);
    try std.testing.expectEqualStrings("three!", document.longestLine().?);
}

test "appendLine to an empty document" {
    var document = try solution.Document.init(gpa, "");
    defer document.deinit();
    try document.appendLine("");
    try expectLines(&.{""}, &document);
}
