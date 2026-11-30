# T01: Writer Basics

## Description

Write greetings, CSV rows, rules, key-value pairs and hex dumps to any `std.Io.Writer`.

## Requirements

- Every function writes to `w: *std.Io.Writer` and returns `std.Io.Writer.Error!void`.
- `writeGreeting(w, name: []const u8)` writes `Hello, <name>!` followed by `\n`.
- `writeCsvRow(w, fields: []const []const u8)` writes the fields separated by `,` followed by `\n`; no fields writes only `\n`.
- `writeRule(w, width: usize)` writes `width` `-` bytes followed by `\n`.
- `writeKeyValue(w, key: []const u8, value: i64)` writes `<key>=<value>` with `value` in decimal, followed by `\n`.
- `writeHexDump(w, bytes: []const u8)` writes each byte as two lowercase hex digits, separated by single spaces, followed by `\n`; no bytes writes only `\n`.
- Every function returns `error.WriteFailed` when `w` cannot accept all bytes.

## Docs

- [Hello World](https://ziglang.org/documentation/0.17.1/#Hello-World)
- [std.Io.Writer](https://ziglang.org/documentation/0.17.1/std/#std.Io.Writer)
- [std.Io.Writer.writeAll](https://ziglang.org/documentation/0.17.1/std/#std.Io.Writer.writeAll)
- [std.Io.Writer.writeByte](https://ziglang.org/documentation/0.17.1/std/#std.Io.Writer.writeByte)
- [std.Io.Writer.splatByteAll](https://ziglang.org/documentation/0.17.1/std/#std.Io.Writer.splatByteAll)
- [std.Io.Writer.print](https://ziglang.org/documentation/0.17.1/std/#std.Io.Writer.print)
- [std.Io.Writer.fixed](https://ziglang.org/documentation/0.17.1/std/#std.Io.Writer.fixed)
- [std.Io.Writer.Allocating](https://ziglang.org/documentation/0.17.1/std/#std.Io.Writer.Allocating)

## Done When

- `zig build test -Dmodule=10 -Dtask=01` passes.
