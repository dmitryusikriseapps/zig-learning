/// Returns the five-line usage text, with no trailing newline.
pub fn usage() []const u8 {
    @panic("TODO");
}

/// Returns the number of `\n`-separated lines in `text`.
pub fn lineCount(text: []const u8) usize {
    _ = text;
    @panic("TODO");
}

/// Writes `text` into `out` with special and non-printable bytes escaped and returns the written part.
pub fn escape(text: []const u8, out: []u8) error{NoSpaceLeft}![]u8 {
    _ = text;
    _ = out;
    @panic("TODO");
}

/// Writes `text` into `out` with every escape sequence decoded and returns the written part.
pub fn unescape(text: []const u8, out: []u8) error{InvalidEscape}![]u8 {
    _ = text;
    _ = out;
    @panic("TODO");
}
