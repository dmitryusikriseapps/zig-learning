# T06: Run Commands

## Description

Run child processes to completion, capture their output and interpret how they terminated.

## Requirements

- Shell scripts run as `/bin/sh -c <script>`; children never read the standard input of the parent.
- `shell(gpa: std.mem.Allocator, io: std.Io, script: []const u8) std.process.RunError!std.process.RunResult` runs `script` and returns its termination and its complete standard output and error, which the caller frees with `gpa`.
- `ShellError = std.process.RunError || error{CommandFailed}`.
- `shellLine(gpa: std.mem.Allocator, io: std.Io, script: []const u8) ShellError![]u8` runs `script` and returns its standard output without trailing `\n` and `\r` bytes, in an allocation of exactly that length that the caller frees with `gpa`; returns `error.CommandFailed` when the script does not exit with code `0`.
- `exitCode(gpa: std.mem.Allocator, io: std.Io, argv: []const []const u8) std.process.RunError!?u8` runs `argv`, discards its output and returns its exit code, or `null` when it was terminated by a signal or did not exit normally.
- `captureLimited(gpa: std.mem.Allocator, io: std.Io, argv: []const []const u8, max_bytes: usize) std.process.RunError![]u8` runs `argv` and returns its standard output, which the caller frees with `gpa`; returns `error.StreamTooLong` when the output is longer than `max_bytes`.
- A program that cannot be started returns the spawn error, for example `error.FileNotFound`.
- No function leaks memory, including when it returns an error.

## Docs

- [errdefer](https://ziglang.org/documentation/0.17.1/#errdefer)
- [Merging Error Sets](https://ziglang.org/documentation/0.17.1/#Merging-Error-Sets)
- [std.process.run](https://ziglang.org/documentation/0.17.1/std/#std.process.run)
- [std.process.RunOptions](https://ziglang.org/documentation/0.17.1/std/#std.process.RunOptions)
- [std.process.RunResult](https://ziglang.org/documentation/0.17.1/std/#std.process.RunResult)
- [std.process.Child.Term](https://ziglang.org/documentation/0.17.1/std/#std.process.Child.Term)
- [std.Io.Limit](https://ziglang.org/documentation/0.17.1/std/#std.Io.Limit)
- [std.mem.trimEnd](https://ziglang.org/documentation/0.17.1/std/#std.mem.trimEnd)
- [std.mem.Allocator.dupe](https://ziglang.org/documentation/0.17.1/std/#std.mem.Allocator.dupe)

## Done When

- `zig build test -Dmodule=11 -Dtask=06` passes.
