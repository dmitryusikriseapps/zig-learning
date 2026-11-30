# T10: CLI Program

## Description

Build a `wc`-like command-line program that counts lines, words and bytes of files or standard input and reports errors through exit codes.

## Requirements

- `run(io: std.Io, dir: std.Io.Dir, args: []const []const u8, stdin: *std.Io.Reader, stdout: *std.Io.Writer, stderr: *std.Io.Writer) std.Io.Writer.Error!u8` runs the program and returns its exit code; `args` excludes the program name; file paths are relative to `dir`.
- Lines are the number of `\n` bytes; words are maximal runs of bytes that are not ASCII whitespace; bytes are the input length.
- `-l`, `-w` and `-c` select lines, words and bytes in any combination; without any of them all three are selected.
- Every other argument that starts with `-` writes `wc: unknown option '<arg>'\n` to `stderr` and returns `2` without writing to `stdout`, except `--help`, which writes `usage: wc [-l] [-w] [-c] [file...]\n` to `stdout` and returns `0`. The first such argument decides.
- The remaining arguments are file paths, in order. Without paths, `stdin` is counted.
- Each result is one line on `stdout`: the selected counts in the order lines, words, bytes, separated by single spaces, followed by ` <path>` for a file, followed by `\n`.
- With more than one path, a final line has the totals of the files that were read, named `total`.
- A file that cannot be read writes `wc: <path>: <error name>\n` to `stderr` and processing continues; a failure reading `stdin` writes `wc: stdin: ReadFailed\n`; any such failure makes the exit code `1`, otherwise it is `0`.
- Inputs are streamed through fixed-size buffers, never read whole into memory.
- `stdout` and `stderr` are flushed before `run` returns; a failing writer returns `error.WriteFailed`.
- `main(init: std.process.Init) !u8` calls `run` with the process arguments after the program name, the current working directory, and buffered standard input, output and error, and returns its exit code.

## Docs

- [Entry Point](https://ziglang.org/documentation/0.17.1/#Entry-Point)
- [Hello World](https://ziglang.org/documentation/0.17.1/#Hello-World)
- [std.process.Init](https://ziglang.org/documentation/0.17.1/std/#std.process.Init)
- [std.process.Args.toSlice](https://ziglang.org/documentation/0.17.1/std/#std.process.Args.toSlice)
- [std.Io.Dir.cwd](https://ziglang.org/documentation/0.17.1/std/#std.Io.Dir.cwd)
- [std.Io.File.stdin](https://ziglang.org/documentation/0.17.1/std/#std.Io.File.stdin)
- [std.Io.File.stdout](https://ziglang.org/documentation/0.17.1/std/#std.Io.File.stdout)
- [std.Io.File.stderr](https://ziglang.org/documentation/0.17.1/std/#std.Io.File.stderr)
- [std.Io.File.reader](https://ziglang.org/documentation/0.17.1/std/#std.Io.File.reader)
- [std.Io.File.writer](https://ziglang.org/documentation/0.17.1/std/#std.Io.File.writer)
- [std.Io.Reader.readSliceShort](https://ziglang.org/documentation/0.17.1/std/#std.Io.Reader.readSliceShort)
- [std.ascii.isWhitespace](https://ziglang.org/documentation/0.17.1/std/#std.ascii.isWhitespace)

## Done When

- `zig build test -Dmodule=10 -Dtask=10` passes.
