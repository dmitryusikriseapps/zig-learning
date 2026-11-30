/// Returns whether `needle` occurs in `haystack`.
pub fn contains(haystack: []const u8, needle: []const u8) bool {
    _ = haystack;
    _ = needle;
    @panic("TODO");
}

/// Returns the number of non-overlapping occurrences of `needle` in `haystack`.
pub fn countOccurrences(haystack: []const u8, needle: []const u8) usize {
    _ = haystack;
    _ = needle;
    @panic("TODO");
}

/// Returns `text` without `prefix` when `text` starts with `prefix`, otherwise `text`.
pub fn stripPrefix(text: []const u8, prefix: []const u8) []const u8 {
    _ = text;
    _ = prefix;
    @panic("TODO");
}

/// Returns the part of `path` after its last `.`, or `null` when `path` contains no `.`.
pub fn fileExtension(path: []const u8) ?[]const u8 {
    _ = path;
    @panic("TODO");
}

/// Returns field `n` of `line` split on every `delimiter`, or `null` when there are fewer than `n + 1` fields.
pub fn nthField(line: []const u8, delimiter: u8, n: usize) ?[]const u8 {
    _ = line;
    _ = delimiter;
    _ = n;
    @panic("TODO");
}

/// Returns the longest non-empty run of bytes between `delimiter`s, or an empty slice when there is none.
pub fn longestToken(text: []const u8, delimiter: u8) []const u8 {
    _ = text;
    _ = delimiter;
    @panic("TODO");
}
