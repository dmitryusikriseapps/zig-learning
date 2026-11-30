const std = @import("std");

/// Number of files and directories.
pub const Counts = struct {
    files: usize = 0,
    directories: usize = 0,
};

/// Errors returned while walking a directory tree.
pub const WalkError = std.Io.Dir.SelectiveWalker.Error || std.Io.Dir.OpenError;

/// Errors returned by `countByExtension`.
pub const ExtensionError = WalkError || error{InvalidExtension};

/// Errors returned by `totalSize`.
pub const SizeError = WalkError || std.Io.Dir.StatFileError;

/// Creates every directory in `paths`, including missing parents.
pub fn createLayout(io: std.Io, dir: std.Io.Dir, paths: []const []const u8) std.Io.Dir.CreateDirPathError!void {
    _ = io;
    _ = dir;
    _ = paths;
    @panic("TODO");
}

/// Counts the files and directories directly inside `dir`.
pub fn countEntries(io: std.Io, dir: std.Io.Dir) std.Io.Dir.Iterator.Error!Counts {
    _ = io;
    _ = dir;
    @panic("TODO");
}

/// Returns the number of files at any depth whose name ends with `extension`.
pub fn countByExtension(io: std.Io, dir: std.Io.Dir, gpa: std.mem.Allocator, extension: []const u8) ExtensionError!usize {
    _ = io;
    _ = dir;
    _ = gpa;
    _ = extension;
    @panic("TODO");
}

/// Returns the sum of the sizes of all files at any depth.
pub fn totalSize(io: std.Io, dir: std.Io.Dir, gpa: std.mem.Allocator) SizeError!u64 {
    _ = io;
    _ = dir;
    _ = gpa;
    @panic("TODO");
}
