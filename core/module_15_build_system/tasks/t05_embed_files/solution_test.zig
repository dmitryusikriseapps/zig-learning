const std = @import("std");
const solution = @import("solution.zig");

const words_file = @embedFile("data/words.txt");

test "wordsText is the embedded file with a zero sentinel" {
    const text = solution.wordsText();
    try std.testing.expectEqualStrings(words_file, text);
    try std.testing.expectEqual(@as(u8, 0), text[text.len]);
    try std.testing.expectEqual(@as(usize, 288), text.len);
}

test "wordList has every line in order" {
    const words = solution.wordList();
    try std.testing.expectEqual(@as(usize, 39), words.len);
    try std.testing.expectEqualStrings("allocator", words[0]);
    try std.testing.expectEqualStrings("comptime", words[9]);
    try std.testing.expectEqualStrings("writer", words[38]);
    var lines = std.mem.tokenizeScalar(u8, words_file, '\n');
    for (words) |word| try std.testing.expectEqualStrings(lines.next().?, word);
    try std.testing.expectEqual(@as(?[]const u8, null), lines.next());
}

test "isWord finds exactly the listed words" {
    for (solution.wordList()) |word| try std.testing.expect(solution.isWord(word));
    try std.testing.expect(solution.isWord("allocator"));
    try std.testing.expect(solution.isWord("writer"));
    try std.testing.expect(!solution.isWord(""));
    try std.testing.expect(!solution.isWord("alloc"));
    try std.testing.expect(!solution.isWord("allocators"));
    try std.testing.expect(!solution.isWord("Comptime"));
    try std.testing.expect(!solution.isWord("zebra"));
    try std.testing.expect(!solution.isWord("aaa"));
    try std.testing.expect(!solution.isWord("comptime\n"));
}

test "wordsChecksum is the CRC-32 of the file" {
    try std.testing.expectEqual(std.hash.Crc32.hash(words_file), solution.wordsChecksum());
}

test "palette parses the binary file" {
    const colors = solution.palette();
    try std.testing.expectEqual(@as(usize, 6), colors.len);
    try std.testing.expectEqual(solution.Color{ .r = 0, .g = 0, .b = 0 }, colors[0]);
    try std.testing.expectEqual(solution.Color{ .r = 255, .g = 255, .b = 255 }, colors[1]);
    try std.testing.expectEqual(solution.Color{ .r = 247, .g = 164, .b = 29 }, colors[2]);
    try std.testing.expectEqual(solution.Color{ .r = 10, .g = 0, .b = 10 }, colors[5]);
    const file = @embedFile("data/palette.bin");
    for (colors, 0..) |color, i| {
        try std.testing.expectEqualSlices(u8, file[5 + 3 * i ..][0..3], &.{ color.r, color.g, color.b });
    }
}

test "colorIndex finds palette entries" {
    try std.testing.expectEqual(@as(?usize, 0), solution.colorIndex(.{ .r = 0, .g = 0, .b = 0 }));
    try std.testing.expectEqual(@as(?usize, 4), solution.colorIndex(.{ .r = 0, .g = 128, .b = 255 }));
    try std.testing.expectEqual(@as(?usize, 5), solution.colorIndex(.{ .r = 10, .g = 0, .b = 10 }));
    try std.testing.expectEqual(@as(?usize, null), solution.colorIndex(.{ .r = 0, .g = 0, .b = 10 }));
    try std.testing.expectEqual(@as(?usize, null), solution.colorIndex(.{ .r = 0x50, .g = 0x41, .b = 0x4c }));
}
