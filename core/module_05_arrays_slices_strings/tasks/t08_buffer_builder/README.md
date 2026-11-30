# T08: Buffer Builder

## Description

Build text inside a caller-provided buffer without allocating.

## Requirements

- `Builder` has the fields `buffer: []u8` and `len: usize = 0`; `buffer[0..len]` is the text written so far.
- `Builder.init(buffer: []u8) Builder` returns an empty builder over `buffer`.
- `append(self: *Builder, text: []const u8) Error!void` writes `text` after the current text.
- `appendByte(self: *Builder, byte: u8) Error!void` writes `byte` after the current text.
- `appendRepeated(self: *Builder, byte: u8, count: usize) Error!void` writes `count` copies of `byte` after the current text.
- `written(self: *const Builder) []const u8` returns the text written so far.
- `remaining(self: Builder) usize` returns the number of bytes that can still be written.
- `reset(self: *Builder) void` discards the written text and keeps the buffer.
- `pub const Error = error{NoSpaceLeft};` Every append that does not fit returns `error.NoSpaceLeft` and writes nothing.

## Docs

- [Slices](https://ziglang.org/documentation/0.17.1/#Slices)
- [Slicing by Length](https://ziglang.org/documentation/0.17.1/#Slicing-by-Length)
- [@memcpy](https://ziglang.org/documentation/0.17.1/#memcpy)
- [@memset](https://ziglang.org/documentation/0.17.1/#memset)
- [struct](https://ziglang.org/documentation/0.17.1/#struct)
- [Errors](https://ziglang.org/documentation/0.17.1/#Errors)

## Done When

- `zig build test -Dmodule=05 -Dtask=08` passes.
