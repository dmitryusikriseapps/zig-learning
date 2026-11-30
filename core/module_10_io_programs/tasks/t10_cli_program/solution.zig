const std = @import("std");

/// Counts lines, words and bytes of the files in `args`, or of `stdin` without paths, and returns the exit code.
pub fn run(
    io: std.Io,
    dir: std.Io.Dir,
    args: []const []const u8,
    stdin: *std.Io.Reader,
    stdout: *std.Io.Writer,
    stderr: *std.Io.Writer,
) std.Io.Writer.Error!u8 {
    _ = io;
    _ = dir;
    _ = args;
    _ = stdin;
    _ = stdout;
    _ = stderr;
    @panic("TODO");
}

/// Runs `run` with the process arguments, the current working directory and the standard streams.
pub fn main(init: std.process.Init) !u8 {
    _ = init;
    @panic("TODO");
}
