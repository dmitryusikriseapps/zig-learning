const std = @import("std");

/// Writes `Hello, <name>!` followed by a newline.
pub fn writeGreeting(w: *std.Io.Writer, name: []const u8) std.Io.Writer.Error!void {
    _ = w;
    _ = name;
    @panic("TODO");
}

/// Writes `fields` separated by `,` followed by a newline.
pub fn writeCsvRow(w: *std.Io.Writer, fields: []const []const u8) std.Io.Writer.Error!void {
    _ = w;
    _ = fields;
    @panic("TODO");
}

/// Writes `width` `-` bytes followed by a newline.
pub fn writeRule(w: *std.Io.Writer, width: usize) std.Io.Writer.Error!void {
    _ = w;
    _ = width;
    @panic("TODO");
}

/// Writes `<key>=<value>` with `value` in decimal, followed by a newline.
pub fn writeKeyValue(w: *std.Io.Writer, key: []const u8, value: i64) std.Io.Writer.Error!void {
    _ = w;
    _ = key;
    _ = value;
    @panic("TODO");
}

/// Writes each byte as two lowercase hex digits separated by spaces, followed by a newline.
pub fn writeHexDump(w: *std.Io.Writer, bytes: []const u8) std.Io.Writer.Error!void {
    _ = w;
    _ = bytes;
    @panic("TODO");
}
