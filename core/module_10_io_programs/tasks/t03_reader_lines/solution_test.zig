const std = @import("std");
const solution = @import("solution.zig");

test "countLines counts terminated and unterminated lines" {
    var r: std.Io.Reader = .fixed("one\ntwo\nthree");
    try std.testing.expectEqual(@as(usize, 3), try solution.countLines(&r));
    var r2: std.Io.Reader = .fixed("one\ntwo\n");
    try std.testing.expectEqual(@as(usize, 2), try solution.countLines(&r2));
}

test "countLines counts empty lines" {
    var r: std.Io.Reader = .fixed("\n\na\n\n");
    try std.testing.expectEqual(@as(usize, 4), try solution.countLines(&r));
}

test "countLines returns zero for empty input" {
    var r: std.Io.Reader = .fixed("");
    try std.testing.expectEqual(@as(usize, 0), try solution.countLines(&r));
}

test "countLines reads input delivered in chunks" {
    var buffer: [16]u8 = undefined;
    var r: std.testing.Reader = .init(&buffer, &.{ .{ .buffer = "ab" }, .{ .buffer = "c\nd" }, .{ .buffer = "\ne\n" } });
    try std.testing.expectEqual(@as(usize, 3), try solution.countLines(&r.interface));
}

test "countLines reports a line longer than the buffer" {
    var buffer: [4]u8 = undefined;
    var r: std.testing.Reader = .init(&buffer, &.{.{ .buffer = "abcdefgh\n" }});
    try std.testing.expectError(error.StreamTooLong, solution.countLines(&r.interface));
}

test "countLines reports read failures" {
    var r: std.Io.Reader = .failing;
    try std.testing.expectError(error.ReadFailed, solution.countLines(&r));
}

test "sumNumbers adds one number per line" {
    var r: std.Io.Reader = .fixed("10\n-3\n25");
    try std.testing.expectEqual(@as(i64, 32), try solution.sumNumbers(&r));
}

test "sumNumbers trims whitespace and skips blank lines" {
    var r: std.Io.Reader = .fixed("  4\t\r\n\n   \n\t-1 \r\n");
    try std.testing.expectEqual(@as(i64, 3), try solution.sumNumbers(&r));
}

test "sumNumbers returns zero for empty input" {
    var r: std.Io.Reader = .fixed("");
    try std.testing.expectEqual(@as(i64, 0), try solution.sumNumbers(&r));
}

test "sumNumbers reads numbers split across chunks" {
    var buffer: [16]u8 = undefined;
    var r: std.testing.Reader = .init(&buffer, &.{ .{ .buffer = "1\n2" }, .{ .buffer = "0\n3\n" } });
    try std.testing.expectEqual(@as(i64, 24), try solution.sumNumbers(&r.interface));
}

test "sumNumbers rejects lines that are not numbers" {
    var r: std.Io.Reader = .fixed("1\ntwo\n3\n");
    try std.testing.expectError(error.InvalidCharacter, solution.sumNumbers(&r));
}

test "sumNumbers detects overflow of a number" {
    var r: std.Io.Reader = .fixed("9223372036854775808\n");
    try std.testing.expectError(error.Overflow, solution.sumNumbers(&r));
}

test "sumNumbers detects overflow of the sum" {
    var r: std.Io.Reader = .fixed("9223372036854775807\n1\n");
    try std.testing.expectError(error.Overflow, solution.sumNumbers(&r));
}

test "sumNumbers reports stream errors" {
    var failing: std.Io.Reader = .failing;
    try std.testing.expectError(error.ReadFailed, solution.sumNumbers(&failing));
    var buffer: [4]u8 = undefined;
    var long: std.testing.Reader = .init(&buffer, &.{.{ .buffer = "123456\n" }});
    try std.testing.expectError(error.StreamTooLong, solution.sumNumbers(&long.interface));
}

test "findLine returns the first matching line number" {
    var r: std.Io.Reader = .fixed("alpha\nbeta\ngamma\nbeta again\n");
    try std.testing.expectEqual(@as(?usize, 2), try solution.findLine(&r, "beta"));
}

test "findLine matches inside a line and on the last line" {
    var r: std.Io.Reader = .fixed("alpha\nbeta\ngamma");
    try std.testing.expectEqual(@as(?usize, 3), try solution.findLine(&r, "amm"));
}

test "findLine returns null without a match" {
    var r: std.Io.Reader = .fixed("alpha\nbeta\n");
    try std.testing.expectEqual(@as(?usize, null), try solution.findLine(&r, "delta"));
    var empty: std.Io.Reader = .fixed("");
    try std.testing.expectEqual(@as(?usize, null), try solution.findLine(&empty, "a"));
}

test "findLine does not match across lines" {
    var r: std.Io.Reader = .fixed("ab\ncd\n");
    try std.testing.expectEqual(@as(?usize, null), try solution.findLine(&r, "bc"));
}

test "findLine reports stream errors" {
    var failing: std.Io.Reader = .failing;
    try std.testing.expectError(error.ReadFailed, solution.findLine(&failing, "a"));
    var buffer: [4]u8 = undefined;
    var long: std.testing.Reader = .init(&buffer, &.{.{ .buffer = "abcdefgh\n" }});
    try std.testing.expectError(error.StreamTooLong, solution.findLine(&long.interface, "a"));
}
