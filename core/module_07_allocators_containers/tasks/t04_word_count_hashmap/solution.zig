const std = @import("std");
const Allocator = std.mem.Allocator;

/// Number of occurrences of every word.
pub const Counts = std.StringHashMapUnmanaged(u32);

/// Returns case-sensitive word counts of `text`; keys are slices of `text`.
pub fn countWords(gpa: Allocator, text: []const u8) Allocator.Error!Counts {
    _ = gpa;
    _ = text;
    @panic("TODO");
}

/// Returns case-insensitive word counts of `text`; keys are caller-owned lowercase copies.
pub fn countWordsOwned(gpa: Allocator, text: []const u8) Allocator.Error!Counts {
    _ = gpa;
    _ = text;
    @panic("TODO");
}

/// Frees every key of `counts` and then the map itself.
pub fn freeOwned(gpa: Allocator, counts: *Counts) void {
    _ = gpa;
    _ = counts;
    @panic("TODO");
}

/// Returns the word with the highest count, the lexicographically smallest on ties, or `null` when empty.
pub fn mostFrequent(counts: *const Counts) ?[]const u8 {
    _ = counts;
    @panic("TODO");
}
