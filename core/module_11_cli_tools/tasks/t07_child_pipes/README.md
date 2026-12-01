# T07: Child Pipes

## Description

Talk to child processes through pipes: feed their standard input, stream their standard output, and run them in another directory with a replaced environment.

## Requirements

- `PipeError = std.process.RunError || std.process.Child.WaitError || std.Io.Writer.Error || std.Io.Reader.LimitedAllocError || error{CommandFailed}`.
- Every function returns `error.CommandFailed` when the child does not exit with code `0`, a spawn error such as `error.FileNotFound` when it cannot be started, and leaks nothing, including on errors.
- `pipeThrough(gpa: std.mem.Allocator, io: std.Io, argv: []const []const u8, input: []const u8) PipeError![]u8` starts `argv` with piped standard input and output and ignored standard error, writes `input` to the child, closes the child's standard input so it sees the end of the input, then returns everything the child wrote to standard output, which the caller frees with `gpa`. `input` and the output fit into the operating system's pipe buffers.
- `countLines(io: std.Io, argv: []const []const u8) PipeError!u64` starts `argv` with piped standard output and returns the number of `\n` bytes it writes; the output is streamed through a fixed buffer of at most 4 KiB and nothing is allocated.
- `runIn(gpa: std.mem.Allocator, io: std.Io, dir: std.Io.Dir, env: *const std.process.Environ.Map, script: []const u8) PipeError![]u8` runs `/bin/sh -c <script>` with `dir` as the working directory and `env` as the complete environment, and returns its standard output, which the caller frees with `gpa`.

## Docs

- [errdefer](https://ziglang.org/documentation/0.17.1/#errdefer)
- [std.process.spawn](https://ziglang.org/documentation/0.17.1/std/#std.process.spawn)
- [std.process.SpawnOptions](https://ziglang.org/documentation/0.17.1/std/#std.process.SpawnOptions)
- [std.process.SpawnOptions.StdIo](https://ziglang.org/documentation/0.17.1/std/#std.process.SpawnOptions.StdIo)
- [std.process.Child](https://ziglang.org/documentation/0.17.1/std/#std.process.Child)
- [std.process.Child.wait](https://ziglang.org/documentation/0.17.1/std/#std.process.Child.wait)
- [std.process.Child.kill](https://ziglang.org/documentation/0.17.1/std/#std.process.Child.kill)
- [std.process.Child.Cwd](https://ziglang.org/documentation/0.17.1/std/#std.process.Child.Cwd)
- [std.process.run](https://ziglang.org/documentation/0.17.1/std/#std.process.run)
- [std.Io.File.readerStreaming](https://ziglang.org/documentation/0.17.1/std/#std.Io.File.readerStreaming)
- [std.Io.File.writerStreaming](https://ziglang.org/documentation/0.17.1/std/#std.Io.File.writerStreaming)
- [std.Io.Reader.allocRemaining](https://ziglang.org/documentation/0.17.1/std/#std.Io.Reader.allocRemaining)
- [std.Io.Reader.readSliceShort](https://ziglang.org/documentation/0.17.1/std/#std.Io.Reader.readSliceShort)

## Done When

- `zig build test -Dmodule=11 -Dtask=07` passes.
