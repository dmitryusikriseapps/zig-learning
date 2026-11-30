# T05: Buffered Output

## Description

Implement a buffered `std.Io.Writer` that counts the bytes and newlines it passes on, and write a report that is fully flushed.

## Requirements

- `CountingWriter` has the fields `interface: std.Io.Writer`, `out: *std.Io.Writer`, `bytes: u64 = 0` and `newlines: u64 = 0`.
- `CountingWriter.init(out: *std.Io.Writer, buffer: []u8) CountingWriter` returns a writer whose `interface` collects bytes in `buffer` and passes them to `out` only when `buffer` cannot hold them or on `flush`; an empty `buffer` passes every write on immediately.
- Writes go through `&counting.interface`; `counting` must not move after the first write.
- `bytes` and `newlines` count only bytes already passed to `out`.
- `out` receives every written byte in order, including bytes written with `splatByteAll` and `print`.
- Writing or flushing returns `error.WriteFailed` when `out` fails.
- `writeReport(w: *std.Io.Writer, title: []const u8, items: []const []const u8) std.Io.Writer.Error!void` writes `# <title>\n`, then `- <item>\n` for each item, then flushes `w`.

## Docs

- [@fieldParentPtr](https://ziglang.org/documentation/0.17.1/#fieldParentPtr)
- [std.Io.Writer](https://ziglang.org/documentation/0.17.1/std/#std.Io.Writer)
- [std.Io.Writer.VTable](https://ziglang.org/documentation/0.17.1/std/#std.Io.Writer.VTable)
- [std.Io.Writer.flush](https://ziglang.org/documentation/0.17.1/std/#std.Io.Writer.flush)
- [std.Io.Writer.buffered](https://ziglang.org/documentation/0.17.1/std/#std.Io.Writer.buffered)
- [std.Io.Writer.writeAll](https://ziglang.org/documentation/0.17.1/std/#std.Io.Writer.writeAll)
- [std.Io.Writer.Allocating](https://ziglang.org/documentation/0.17.1/std/#std.Io.Writer.Allocating)
- [std.mem.countScalar](https://ziglang.org/documentation/0.17.1/std/#std.mem.countScalar)

## Done When

- `zig build test -Dmodule=10 -Dtask=05` passes.
