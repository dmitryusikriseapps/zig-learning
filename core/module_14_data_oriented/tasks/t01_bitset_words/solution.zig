/// Returns the number of set bits in `words`.
pub fn count(words: []const u64) usize {
    _ = words;
    @panic("TODO");
}

/// Returns the number of set bits at positions below `index`.
pub fn rank(words: []const u64, index: usize) usize {
    _ = words;
    _ = index;
    @panic("TODO");
}

/// Returns the lowest set position that is `from` or higher, or `null` when there is none.
pub fn firstSet(words: []const u64, from: usize) ?usize {
    _ = words;
    _ = from;
    @panic("TODO");
}

/// Returns the lowest unset position that is `from` or higher, or `null` when there is none.
pub fn firstUnset(words: []const u64, from: usize) ?usize {
    _ = words;
    _ = from;
    @panic("TODO");
}

/// Returns the highest set position, or `null` when no bit is set.
pub fn lastSet(words: []const u64) ?usize {
    _ = words;
    @panic("TODO");
}

/// Returns the position of the set bit with zero-based rank `n`, or `null` when fewer bits are set.
pub fn select(words: []const u64, n: usize) ?usize {
    _ = words;
    _ = n;
    @panic("TODO");
}

/// Writes the set positions in ascending order into `out` and returns the filled part.
pub fn collect(words: []const u64, out: []usize) []usize {
    _ = words;
    _ = out;
    @panic("TODO");
}
