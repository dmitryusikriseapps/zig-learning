# T07: Directories

## Description

Create nested directories, list a directory and walk a directory tree to count and measure files.

## Requirements

- Every path is relative to `dir` and every operation uses `io`; `dir` is opened with `.iterate = true` where listing or walking is required.
- `createLayout(io: std.Io, dir: std.Io.Dir, paths: []const []const u8) std.Io.Dir.CreateDirPathError!void` creates every directory in `paths` including missing parents; existing directories are not an error; a path through a file returns `error.NotDir`.
- `Counts{ files: usize = 0, directories: usize = 0 }` holds entry counts.
- `countEntries(io: std.Io, dir: std.Io.Dir) std.Io.Dir.Iterator.Error!Counts` counts the files and directories directly inside `dir`; other entry kinds are ignored.
- `WalkError = std.Io.Dir.SelectiveWalker.Error || std.Io.Dir.OpenError`.
- `ExtensionError = WalkError || error{InvalidExtension}`.
- `countByExtension(io: std.Io, dir: std.Io.Dir, gpa: std.mem.Allocator, extension: []const u8) ExtensionError!usize` returns the number of files at any depth whose name ends with `extension`, case-sensitively; directories never count; an `extension` that does not start with `.` or has no bytes after `.` returns `error.InvalidExtension`.
- `SizeError = WalkError || std.Io.Dir.StatFileError`.
- `totalSize(io: std.Io, dir: std.Io.Dir, gpa: std.mem.Allocator) SizeError!u64` returns the sum of the sizes of all files at any depth.
- Every allocation uses `gpa` and is freed before returning.

## Docs

- [std.Io.Dir](https://ziglang.org/documentation/0.17.1/std/#std.Io.Dir)
- [std.Io.Dir.createDirPath](https://ziglang.org/documentation/0.17.1/std/#std.Io.Dir.createDirPath)
- [std.Io.Dir.iterate](https://ziglang.org/documentation/0.17.1/std/#std.Io.Dir.iterate)
- [std.Io.Dir.Iterator](https://ziglang.org/documentation/0.17.1/std/#std.Io.Dir.Iterator)
- [std.Io.Dir.Entry](https://ziglang.org/documentation/0.17.1/std/#std.Io.Dir.Entry)
- [std.Io.Dir.walk](https://ziglang.org/documentation/0.17.1/std/#std.Io.Dir.walk)
- [std.Io.Dir.Walker](https://ziglang.org/documentation/0.17.1/std/#std.Io.Dir.Walker)
- [std.Io.Dir.statFile](https://ziglang.org/documentation/0.17.1/std/#std.Io.Dir.statFile)
- [std.Io.File.Kind](https://ziglang.org/documentation/0.17.1/std/#std.Io.File.Kind)
- [std.mem.endsWith](https://ziglang.org/documentation/0.17.1/std/#std.mem.endsWith)

## Done When

- `zig build test -Dmodule=10 -Dtask=07` passes.
