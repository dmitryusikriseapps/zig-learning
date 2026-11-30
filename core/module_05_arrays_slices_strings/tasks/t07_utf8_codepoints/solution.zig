/// Returns the number of code points in `text`, or `error.InvalidUtf8` when `text` is not valid UTF-8.
pub fn codepointCount(text: []const u8) error{InvalidUtf8}!usize {
    _ = text;
    @panic("TODO");
}

/// Returns the first code point of `text`, or `null` when `text` is empty.
pub fn firstCodepoint(text: []const u8) ?u21 {
    _ = text;
    @panic("TODO");
}

/// Returns whether `codepoint` occurs in `text`.
pub fn containsCodepoint(text: []const u8, codepoint: u21) bool {
    _ = text;
    _ = codepoint;
    @panic("TODO");
}

/// Writes the UTF-8 encoding of `codepoint` to the start of `out` and returns the written part.
pub fn encode(codepoint: u21, out: []u8) error{ InvalidCodepoint, NoSpaceLeft }![]u8 {
    _ = codepoint;
    _ = out;
    @panic("TODO");
}

/// Writes the code points of `text` in reverse order into `out` and returns the written part.
pub fn reverseCodepoints(text: []const u8, out: []u8) []u8 {
    _ = text;
    _ = out;
    @panic("TODO");
}
