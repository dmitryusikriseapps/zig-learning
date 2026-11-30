const std = @import("std");

/// Errors returned when reading lines.
pub const LineError = error{ ReadFailed, StreamTooLong };

/// Errors returned by `sumNumbers`.
pub const SumError = LineError || std.fmt.ParseIntError;

/// Returns the number of lines in `r`, including empty ones.
pub fn countLines(r: *std.Io.Reader) LineError!usize {
    _ = r;
    @panic("TODO");
}

/// Returns the sum of one decimal `i64` per line, skipping blank lines.
pub fn sumNumbers(r: *std.Io.Reader) SumError!i64 {
    _ = r;
    @panic("TODO");
}

/// Returns the 1-based number of the first line containing `needle`, or `null`.
pub fn findLine(r: *std.Io.Reader, needle: []const u8) LineError!?usize {
    _ = r;
    _ = needle;
    @panic("TODO");
}
