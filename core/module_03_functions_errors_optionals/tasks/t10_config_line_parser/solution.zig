/// Errors returned for malformed configuration lines.
pub const ConfigError = error{ MissingEquals, EmptyKey, EmptyValue, InvalidNumber, Overflow, InvalidBool };

/// Returns whether `line` is blank or a comment.
pub fn isIgnorable(line: []const u8) bool {
    _ = line;
    @panic("TODO");
}

/// Returns the index of the first `'='` in `line`, or `null`.
pub fn findEquals(line: []const u8) ?usize {
    _ = line;
    @panic("TODO");
}

/// Returns whether the key of `line` equals `key`.
pub fn keyMatches(line: []const u8, key: []const u8) ConfigError!bool {
    _ = line;
    _ = key;
    @panic("TODO");
}

/// Returns the value of `line` read as unsigned decimal digits.
pub fn numberValue(line: []const u8) ConfigError!u32 {
    _ = line;
    @panic("TODO");
}

/// Returns the value of `line` read as `true` or `false`.
pub fn boolValue(line: []const u8) ConfigError!bool {
    _ = line;
    @panic("TODO");
}

/// Returns `null` when the key of `line` is not `key`, otherwise `numberValue(line)`.
pub fn lookupNumber(line: []const u8, key: []const u8) ConfigError!?u32 {
    _ = line;
    _ = key;
    @panic("TODO");
}

/// Returns `lookupNumber(line, key)`, or `default` when it returns `null` or any error.
pub fn numberOr(line: []const u8, key: []const u8, default: u32) u32 {
    _ = line;
    _ = key;
    _ = default;
    @panic("TODO");
}
