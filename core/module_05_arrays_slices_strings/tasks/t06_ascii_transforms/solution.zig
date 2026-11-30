/// Writes `text` with ASCII letters uppercased into `out` and returns the written part of `out`.
pub fn toUpperInto(text: []const u8, out: []u8) []u8 {
    _ = text;
    _ = out;
    @panic("TODO");
}

/// Lowercases every ASCII letter of `text` in place.
pub fn lowerInPlace(text: []u8) void {
    _ = text;
    @panic("TODO");
}

/// Writes `text` into `out` with the first byte of every word uppercased and every other letter lowercased.
pub fn capitalizeWords(text: []const u8, out: []u8) []u8 {
    _ = text;
    _ = out;
    @panic("TODO");
}

/// Returns `text` without leading and trailing ASCII whitespace.
pub fn trimWhitespace(text: []const u8) []const u8 {
    _ = text;
    @panic("TODO");
}

/// Returns whether `a` and `b` are equal when ASCII case is ignored.
pub fn equalIgnoreCase(a: []const u8, b: []const u8) bool {
    _ = a;
    _ = b;
    @panic("TODO");
}

/// Returns whether `text` is a non-empty identifier of ASCII letters, digits and `_` not starting with a digit.
pub fn isIdentifier(text: []const u8) bool {
    _ = text;
    @panic("TODO");
}
