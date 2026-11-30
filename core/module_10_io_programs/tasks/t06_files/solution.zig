const std = @import("std");

/// Errors returned by `appendLine`.
pub const AppendError = std.Io.File.OpenError || std.Io.File.LengthError || std.Io.File.WritePositionalError;

/// Errors returned by `copyUppercase`.
pub const CopyError = std.Io.File.OpenError || std.Io.File.Reader.Error || std.Io.File.Writer.Error;

/// Creates or truncates `sub_path` and writes `text` to it.
pub fn writeText(io: std.Io, dir: std.Io.Dir, sub_path: []const u8, text: []const u8) std.Io.Dir.WriteFileError!void {
    _ = io;
    _ = dir;
    _ = sub_path;
    _ = text;
    @panic("TODO");
}

/// Returns the contents of `sub_path`, owned by the caller; files longer than `max_bytes` are rejected.
pub fn readText(io: std.Io, dir: std.Io.Dir, sub_path: []const u8, gpa: std.mem.Allocator, max_bytes: usize) std.Io.Dir.ReadFileAllocError![]u8 {
    _ = io;
    _ = dir;
    _ = sub_path;
    _ = gpa;
    _ = max_bytes;
    @panic("TODO");
}

/// Appends `line` and a newline to `sub_path`, creating the file when missing.
pub fn appendLine(io: std.Io, dir: std.Io.Dir, sub_path: []const u8, line: []const u8) AppendError!void {
    _ = io;
    _ = dir;
    _ = sub_path;
    _ = line;
    @panic("TODO");
}

/// Returns the size of `sub_path` in bytes.
pub fn fileSize(io: std.Io, dir: std.Io.Dir, sub_path: []const u8) std.Io.Dir.StatFileError!u64 {
    _ = io;
    _ = dir;
    _ = sub_path;
    @panic("TODO");
}

/// Streams `src_path` into `dst_path`, converting ASCII letters to uppercase.
pub fn copyUppercase(io: std.Io, dir: std.Io.Dir, src_path: []const u8, dst_path: []const u8) CopyError!void {
    _ = io;
    _ = dir;
    _ = src_path;
    _ = dst_path;
    @panic("TODO");
}
