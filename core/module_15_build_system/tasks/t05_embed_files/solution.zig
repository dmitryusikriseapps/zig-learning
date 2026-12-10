const std = @import("std");

/// An RGB color of the palette.
pub const Color = struct { r: u8, g: u8, b: u8 };

/// Returns the embedded contents of `data/words.txt`.
pub fn wordsText() [:0]const u8 {
    @panic("TODO");
}

/// Returns the lines of `data/words.txt`, split at compile time.
pub fn wordList() []const []const u8 {
    @panic("TODO");
}

/// Returns whether `word` is one of the lines of `data/words.txt`.
pub fn isWord(word: []const u8) bool {
    _ = word;
    @panic("TODO");
}

/// Returns the CRC-32 of `data/words.txt`, computed at compile time.
pub fn wordsChecksum() u32 {
    @panic("TODO");
}

/// Returns the colors of `data/palette.bin`, parsed at compile time.
pub fn palette() []const Color {
    @panic("TODO");
}

/// Returns the index of the first palette entry equal to `color`, or `null`.
pub fn colorIndex(color: Color) ?usize {
    _ = color;
    @panic("TODO");
}
