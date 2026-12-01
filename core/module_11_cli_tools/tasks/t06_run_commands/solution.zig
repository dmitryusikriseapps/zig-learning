const std = @import("std");

/// Errors returned by `shellLine`.
pub const ShellError = std.process.RunError || error{CommandFailed};

/// Runs `/bin/sh -c script` and returns its termination and complete output.
pub fn shell(gpa: std.mem.Allocator, io: std.Io, script: []const u8) std.process.RunError!std.process.RunResult {
    _ = gpa;
    _ = io;
    _ = script;
    @panic("TODO");
}

/// Runs `/bin/sh -c script` and returns its standard output without trailing line breaks.
pub fn shellLine(gpa: std.mem.Allocator, io: std.Io, script: []const u8) ShellError![]u8 {
    _ = gpa;
    _ = io;
    _ = script;
    @panic("TODO");
}

/// Runs `argv` and returns its exit code, or `null` when it did not exit normally.
pub fn exitCode(gpa: std.mem.Allocator, io: std.Io, argv: []const []const u8) std.process.RunError!?u8 {
    _ = gpa;
    _ = io;
    _ = argv;
    @panic("TODO");
}

/// Runs `argv` and returns its standard output, which must not be longer than `max_bytes`.
pub fn captureLimited(gpa: std.mem.Allocator, io: std.Io, argv: []const []const u8, max_bytes: usize) std.process.RunError![]u8 {
    _ = gpa;
    _ = io;
    _ = argv;
    _ = max_bytes;
    @panic("TODO");
}
