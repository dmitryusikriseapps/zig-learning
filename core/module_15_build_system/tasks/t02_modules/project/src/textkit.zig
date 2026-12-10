//! Word statistics for ASCII text.

const std = @import("std");
const charset = @import("charset");

/// Returns the number of maximal runs of word bytes in `text`.
pub fn countWords(text: []const u8) usize {
    var count: usize = 0;
    var in_word = false;
    for (text) |c| {
        const word_byte = charset.isWordByte(c);
        if (word_byte and !in_word) count += 1;
        in_word = word_byte;
    }
    return count;
}

/// Returns the first longest run of word bytes in `text`, or `""` without words.
pub fn longestWord(text: []const u8) []const u8 {
    var best: []const u8 = "";
    var start: usize = 0;
    for (text, 0..) |c, i| {
        if (!charset.isWordByte(c)) {
            start = i + 1;
        } else if (i + 1 - start > best.len) {
            best = text[start .. i + 1];
        }
    }
    return best;
}

test countWords {
    try std.testing.expectEqual(@as(usize, 0), countWords(""));
    try std.testing.expectEqual(@as(usize, 3), countWords("  one, two-three "));
    try std.testing.expectEqual(@as(usize, 2), countWords("don't panic"));
}

test longestWord {
    try std.testing.expectEqualStrings("", longestWord("  --  "));
    try std.testing.expectEqualStrings("three", longestWord("one three seven"));
    try std.testing.expectEqualStrings("don't", longestWord("don't panic"));
}
