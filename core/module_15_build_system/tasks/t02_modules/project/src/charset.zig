//! Byte classes for words.

const std = @import("std");

/// Returns whether `c` belongs to a word: an ASCII letter, a digit or `'`.
pub fn isWordByte(c: u8) bool {
    return std.ascii.isAlphanumeric(c) or c == '\'';
}

test isWordByte {
    try std.testing.expect(isWordByte('a'));
    try std.testing.expect(isWordByte('7'));
    try std.testing.expect(isWordByte('\''));
    try std.testing.expect(!isWordByte(' '));
    try std.testing.expect(!isWordByte('-'));
}
