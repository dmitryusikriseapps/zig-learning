const std = @import("std");

/// Writes the usage line and one line per flag of `Flags`, followed by the `--help` line.
pub fn writeHelp(comptime Flags: type, w: *std.Io.Writer, program: []const u8) std.Io.Writer.Error!void {
    _ = Flags;
    _ = w;
    _ = program;
    @panic("TODO");
}
