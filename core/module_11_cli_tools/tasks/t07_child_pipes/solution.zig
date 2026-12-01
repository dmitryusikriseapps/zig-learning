const std = @import("std");

/// Errors returned by every function of this task.
pub const PipeError = std.process.RunError || std.process.Child.WaitError || std.Io.Writer.Error || std.Io.Reader.LimitedAllocError || error{CommandFailed};

/// Writes `input` to the standard input of `argv` and returns its standard output.
pub fn pipeThrough(gpa: std.mem.Allocator, io: std.Io, argv: []const []const u8, input: []const u8) PipeError![]u8 {
    _ = gpa;
    _ = io;
    _ = argv;
    _ = input;
    @panic("TODO");
}

/// Returns the number of `\n` bytes that `argv` writes to its standard output, without allocating.
pub fn countLines(io: std.Io, argv: []const []const u8) PipeError!u64 {
    _ = io;
    _ = argv;
    @panic("TODO");
}

/// Runs `/bin/sh -c script` in `dir` with exactly the environment `env` and returns its standard output.
pub fn runIn(gpa: std.mem.Allocator, io: std.Io, dir: std.Io.Dir, env: *const std.process.Environ.Map, script: []const u8) PipeError![]u8 {
    _ = gpa;
    _ = io;
    _ = dir;
    _ = env;
    _ = script;
    @panic("TODO");
}
