# T06: Files

## Description

Create, read, append to, measure and transform files inside a directory handle.

## Requirements

- Every path is relative to `dir` and every operation uses `io`.
- `writeText(io: std.Io, dir: std.Io.Dir, sub_path: []const u8, text: []const u8) std.Io.Dir.WriteFileError!void` creates or truncates the file and writes `text`.
- `readText(io: std.Io, dir: std.Io.Dir, sub_path: []const u8, gpa: std.mem.Allocator, max_bytes: usize) std.Io.Dir.ReadFileAllocError![]u8` returns the whole file, owned by the caller; a file longer than `max_bytes` returns `error.StreamTooLong`.
- `AppendError = std.Io.File.OpenError || std.Io.File.LengthError || std.Io.File.WritePositionalError`.
- `appendLine(io: std.Io, dir: std.Io.Dir, sub_path: []const u8, line: []const u8) AppendError!void` writes `line` followed by `\n` at the end of the file, creating it when missing and keeping existing contents.
- `fileSize(io: std.Io, dir: std.Io.Dir, sub_path: []const u8) std.Io.Dir.StatFileError!u64` returns the size of the file in bytes.
- `CopyError = std.Io.File.OpenError || std.Io.File.Reader.Error || std.Io.File.Writer.Error`.
- `copyUppercase(io: std.Io, dir: std.Io.Dir, src_path: []const u8, dst_path: []const u8) CopyError!void` streams `src_path` into a created or truncated `dst_path` through fixed-size buffers, converting ASCII letters to uppercase; it never holds the whole file in memory.
- A missing file or parent directory returns `error.FileNotFound` from every function except `appendLine` on a missing file.

## Docs

- [defer](https://ziglang.org/documentation/0.17.1/#defer)
- [std.Io.Dir](https://ziglang.org/documentation/0.17.1/std/#std.Io.Dir)
- [std.Io.Dir.createFile](https://ziglang.org/documentation/0.17.1/std/#std.Io.Dir.createFile)
- [std.Io.Dir.openFile](https://ziglang.org/documentation/0.17.1/std/#std.Io.Dir.openFile)
- [std.Io.Dir.writeFile](https://ziglang.org/documentation/0.17.1/std/#std.Io.Dir.writeFile)
- [std.Io.Dir.readFileAlloc](https://ziglang.org/documentation/0.17.1/std/#std.Io.Dir.readFileAlloc)
- [std.Io.Dir.statFile](https://ziglang.org/documentation/0.17.1/std/#std.Io.Dir.statFile)
- [std.Io.File](https://ziglang.org/documentation/0.17.1/std/#std.Io.File)
- [std.Io.File.length](https://ziglang.org/documentation/0.17.1/std/#std.Io.File.length)
- [std.Io.File.writePositionalAll](https://ziglang.org/documentation/0.17.1/std/#std.Io.File.writePositionalAll)
- [std.Io.File.reader](https://ziglang.org/documentation/0.17.1/std/#std.Io.File.reader)
- [std.Io.File.writer](https://ziglang.org/documentation/0.17.1/std/#std.Io.File.writer)
- [std.Io.Limit](https://ziglang.org/documentation/0.17.1/std/#std.Io.Limit)
- [std.ascii.toUpper](https://ziglang.org/documentation/0.17.1/std/#std.ascii.toUpper)

## Done When

- `zig build test -Dmodule=10 -Dtask=06` passes.
