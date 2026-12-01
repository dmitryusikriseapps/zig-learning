const std = @import("std");
const Allocator = std.mem.Allocator;

/// Returns the number of ASCII vowels in `text`, counted by C without allocating.
pub fn countVowels(text: [:0]const u8) usize {
    _ = text;
    @panic("TODO");
}

/// Returns the number of ASCII vowels in `text`, counted by C on a temporary zero-terminated copy.
pub fn countVowelsAlloc(gpa: Allocator, text: []const u8) Allocator.Error!usize {
    _ = gpa;
    _ = text;
    @panic("TODO");
}

/// Returns the C color name of `code`, or `null` when C has none.
pub fn colorName(code: i32) ?[]const u8 {
    _ = code;
    @panic("TODO");
}

/// Returns a caller-owned zero-terminated upper-case copy of `text`, converted by C.
pub fn upperCopy(gpa: Allocator, text: []const u8) Allocator.Error![:0]u8 {
    _ = gpa;
    _ = text;
    @panic("TODO");
}

/// Returns the index of the first `char` in `text` found by C, or `null`.
pub fn findChar(text: [:0]const u8, char: u8) ?usize {
    _ = text;
    _ = char;
    @panic("TODO");
}

/// Returns the number of bytes before the terminating `0` of `text`.
pub fn cLength(text: [*:0]const u8) usize {
    _ = text;
    @panic("TODO");
}
