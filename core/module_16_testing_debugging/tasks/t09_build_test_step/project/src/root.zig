//! Turns titles into URL slugs such as `hello-world`.

const std = @import("std");

/// Writes the slug of `text` to `out` and returns it: ASCII letters and digits in lower case,
/// every run of other bytes between them as one `-`, and no `-` at either end.
pub fn slugify(out: []u8, text: []const u8) error{NoSpaceLeft}![]u8 {
    var len: usize = 0;
    var pending_dash = false;
    for (text) |c| {
        if (!std.ascii.isAlphanumeric(c)) {
            pending_dash = len > 0;
            continue;
        }
        if (pending_dash) {
            if (len == out.len) return error.NoSpaceLeft;
            out[len] = '-';
            len += 1;
            pending_dash = false;
        }
        if (len == out.len) return error.NoSpaceLeft;
        out[len] = std.ascii.toLower(c);
        len += 1;
    }
    return out[0..len];
}

/// Returns whether `text` is a slug that `slugify` could have produced.
pub fn isSlug(text: []const u8) bool {
    if (text.len == 0) return true;
    if (text[0] == '-' or text[text.len - 1] == '-') return false;
    for (text, 0..) |c, i| {
        if (c == '-') {
            if (text[i - 1] == '-') return false;
        } else if (!std.ascii.isLower(c) and !std.ascii.isDigit(c)) return false;
    }
    return true;
}

test "slugify lowercases and joins words" {
    var buffer: [64]u8 = undefined;
    try std.testing.expectEqualStrings("hello-world", try slugify(&buffer, "Hello World"));
    try std.testing.expectEqualStrings("zig-0-17-1", try slugify(&buffer, "Zig 0.17.1"));
}

test "slugify trims separators" {
    var buffer: [64]u8 = undefined;
    try std.testing.expectEqualStrings("a-b", try slugify(&buffer, "  --a  !!  b?? "));
    try std.testing.expectEqualStrings("", try slugify(&buffer, "?!"));
}

test "slugify reports short buffers" {
    var buffer: [4]u8 = undefined;
    try std.testing.expectError(error.NoSpaceLeft, slugify(&buffer, "abcde"));
    try std.testing.expectError(error.NoSpaceLeft, slugify(&buffer, "abcd e"));
    try std.testing.expectEqualStrings("abcd", try slugify(&buffer, "ABCD!"));
}

test "isSlug accepts what slugify produces" {
    try std.testing.expect(isSlug("hello-world"));
    try std.testing.expect(isSlug(""));
    try std.testing.expect(!isSlug("-hello"));
    try std.testing.expect(!isSlug("hello--world"));
    try std.testing.expect(!isSlug("Hello"));
}

test "slugify matches the fixtures" {
    const fixtures = @import("fixtures");
    var buffer: [64]u8 = undefined;
    for (fixtures.titles) |title| {
        try std.testing.expectEqualStrings(title.slug, try slugify(&buffer, title.text));
    }
}

test "slugify always produces slugs" {
    if (!@import("test_options").slow_tests) return error.SkipZigTest;
    var text: [3]u8 = undefined;
    var buffer: [8]u8 = undefined;
    for (0..256) |a| for (0..256) |b| for ([_]u8{ ' ', 'Z', '-', 0xff }) |c| {
        text = .{ @intCast(a), @intCast(b), c };
        try std.testing.expect(isSlug(try slugify(&buffer, &text)));
    };
}
