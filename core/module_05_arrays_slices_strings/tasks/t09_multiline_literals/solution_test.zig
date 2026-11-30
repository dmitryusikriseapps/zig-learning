const std = @import("std");
const solution = @import("solution.zig");

test "usage returns the help text" {
    const expected =
        \\Usage: tool [options] <file>
        \\
        \\Options:
        \\  -h, --help     Print this help
        \\  -v, --verbose  Print more output
    ;
    try std.testing.expectEqualStrings(expected, solution.usage());
}

test "usage has no trailing newline" {
    const text = solution.usage();
    try std.testing.expect(text[text.len - 1] != '\n');
}

test "lineCount counts lines" {
    try std.testing.expectEqual(@as(usize, 1), solution.lineCount("one"));
    try std.testing.expectEqual(@as(usize, 3), solution.lineCount("a\n\nb"));
    try std.testing.expectEqual(@as(usize, 5), solution.lineCount(solution.usage()));
}

test "lineCount ignores a trailing newline" {
    try std.testing.expectEqual(@as(usize, 1), solution.lineCount("a\n"));
    try std.testing.expectEqual(@as(usize, 1), solution.lineCount("\n"));
    try std.testing.expectEqual(@as(usize, 2), solution.lineCount("\n\n"));
}

test "lineCount of empty text is zero" {
    try std.testing.expectEqual(@as(usize, 0), solution.lineCount(""));
}

test "escape replaces named escapes" {
    var out: [64]u8 = undefined;
    try std.testing.expectEqualStrings("a\\nb\\tc\\r", try solution.escape("a\nb\tc\r", &out));
    try std.testing.expectEqualStrings("say \\\"hi\\\" \\\\o/", try solution.escape("say \"hi\" \\o/", &out));
}

test "escape writes hex for other bytes" {
    var out: [64]u8 = undefined;
    try std.testing.expectEqualStrings("\\x00\\x1b\\x7f\\xff", try solution.escape("\x00\x1b\x7f\xff", &out));
    try std.testing.expectEqualStrings("caf\\xc3\\xa9", try solution.escape("café", &out));
}

test "escape copies printable text" {
    var out: [16]u8 = undefined;
    try std.testing.expectEqualStrings("plain ~text!", try solution.escape("plain ~text!", &out));
    try std.testing.expectEqualStrings("", try solution.escape("", &out));
}

test "escape fits exactly" {
    var out: [4]u8 = undefined;
    try std.testing.expectEqualStrings("\\x01", try solution.escape("\x01", &out));
}

test "escape returns NoSpaceLeft" {
    var out: [3]u8 = undefined;
    try std.testing.expectError(error.NoSpaceLeft, solution.escape("\x01", &out));
    try std.testing.expectError(error.NoSpaceLeft, solution.escape("abcd", &out));
    try std.testing.expectError(error.NoSpaceLeft, solution.escape("ab\n", &out));
}

test "unescape decodes every escape" {
    var out: [64]u8 = undefined;
    try std.testing.expectEqualStrings("a\nb\tc\r\"\\", try solution.unescape("a\\nb\\tc\\r\\\"\\\\", &out));
    try std.testing.expectEqualStrings("\x00\x1b\xff\xab", try solution.unescape("\\x00\\x1B\\xff\\xAb", &out));
}

test "unescape copies plain text" {
    var out: [16]u8 = undefined;
    try std.testing.expectEqualStrings("plain", try solution.unescape("plain", &out));
    try std.testing.expectEqualStrings("", try solution.unescape("", &out));
}

test "unescape reverses escape" {
    const original = "tab\there \"quoted\" \\ caf\u{e9}\x00";
    var escaped: [64]u8 = undefined;
    var unescaped: [64]u8 = undefined;
    const text = try solution.escape(original, &escaped);
    try std.testing.expectEqualStrings(original, try solution.unescape(text, &unescaped));
}

test "unescape rejects unknown escapes" {
    var out: [16]u8 = undefined;
    try std.testing.expectError(error.InvalidEscape, solution.unescape("\\q", &out));
    try std.testing.expectError(error.InvalidEscape, solution.unescape("\\0", &out));
}

test "unescape rejects a trailing backslash" {
    var out: [16]u8 = undefined;
    try std.testing.expectError(error.InvalidEscape, solution.unescape("abc\\", &out));
}

test "unescape rejects bad hex escapes" {
    var out: [16]u8 = undefined;
    try std.testing.expectError(error.InvalidEscape, solution.unescape("\\x4", &out));
    try std.testing.expectError(error.InvalidEscape, solution.unescape("\\xg0", &out));
    try std.testing.expectError(error.InvalidEscape, solution.unescape("\\x", &out));
}
