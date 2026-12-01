const std = @import("std");

/// The value of the `--color` flag.
pub const ColorChoice = enum { auto, always, never };

/// The flags of `zcheck`.
pub const Flags = struct {
    fail_fast: bool = false,
    quiet: bool = false,
    verbose: bool = false,
    color: ColorChoice = .auto,
};

/// Errors returned by `run`.
pub const RunError = std.Io.Terminal.SetColorError || std.mem.Allocator.Error;

/// Lists or runs the checks named by `args` and returns the exit code.
pub fn run(
    gpa: std.mem.Allocator,
    io: std.Io,
    dir: std.Io.Dir,
    args: []const []const u8,
    stdout: std.Io.Terminal,
    stderr: *std.Io.Writer,
) RunError!u8 {
    _ = gpa;
    _ = io;
    _ = dir;
    _ = args;
    _ = stdout;
    _ = stderr;
    @panic("TODO");
}

/// Runs `run` with the process arguments, the current working directory and the standard streams.
pub fn main(init: std.process.Init) !u8 {
    _ = init;
    @panic("TODO");
}
