const std = @import("std");

/// Errors returned by `stripEscapes`.
pub const StripError = error{NoSpaceLeft};

/// Returns the color used for messages of `level`.
pub fn levelColor(level: std.log.Level) std.Io.Terminal.Color {
    _ = level;
    @panic("TODO");
}

/// Writes `[PASS] <message>\n` or `[FAIL] <message>\n` with a bold green or red tag.
pub fn writeStatus(t: std.Io.Terminal, passed: bool, message: []const u8) std.Io.Terminal.SetColorError!void {
    _ = t;
    _ = passed;
    _ = message;
    @panic("TODO");
}

/// Writes one line of a unified diff, colored by its prefix, followed by `\n`.
pub fn writeDiffLine(t: std.Io.Terminal, line: []const u8) std.Io.Terminal.SetColorError!void {
    _ = t;
    _ = line;
    @panic("TODO");
}

/// Copies `input` into `buffer` without escape sequences and returns the written part.
pub fn stripEscapes(input: []const u8, buffer: []u8) StripError![]u8 {
    _ = input;
    _ = buffer;
    @panic("TODO");
}
