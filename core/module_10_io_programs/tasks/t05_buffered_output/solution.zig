const std = @import("std");

/// A buffered writer that counts the bytes and newlines it passes on to `out`.
pub const CountingWriter = struct {
    /// Writer interface; write through `&counting.interface`.
    interface: std.Io.Writer,
    /// Destination that receives every byte leaving the buffer.
    out: *std.Io.Writer,
    /// Number of bytes passed to `out`.
    bytes: u64 = 0,
    /// Number of `\n` bytes passed to `out`.
    newlines: u64 = 0,

    /// Returns a counting writer that buffers into `buffer` and passes bytes to `out`.
    pub fn init(out: *std.Io.Writer, buffer: []u8) CountingWriter {
        _ = out;
        _ = buffer;
        @panic("TODO");
    }
};

/// Writes `# <title>`, one `- <item>` line per item, then flushes `w`.
pub fn writeReport(w: *std.Io.Writer, title: []const u8, items: []const []const u8) std.Io.Writer.Error!void {
    _ = w;
    _ = title;
    _ = items;
    @panic("TODO");
}
