const std = @import("std");

/// How `grep` selects and writes lines.
pub const Options = struct {
    ignore_case: bool = false,
    line_numbers: bool = false,
    invert: bool = false,
    max_count: ?usize = null,
};

/// Errors returned by `grep`.
pub const GrepError = std.Io.Terminal.SetColorError || error{ ReadFailed, StreamTooLong, EmptyPattern };

/// Writes the lines of `r` selected by `pattern` and `options` to `t` and returns their number.
pub fn grep(r: *std.Io.Reader, t: std.Io.Terminal, pattern: []const u8, options: Options) GrepError!usize {
    _ = r;
    _ = t;
    _ = pattern;
    _ = options;
    @panic("TODO");
}
