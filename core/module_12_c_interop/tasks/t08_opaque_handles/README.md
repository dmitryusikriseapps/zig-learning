# T08: Opaque Handles

## Description

Wrap a C object that Zig only knows through a pointer to an `opaque` type in a Zig struct with methods and Zig errors.

## Requirements

- `c/buffer.c` is compiled into the task and defines a byte buffer whose layout is private to C. Declare an `opaque` type for it and these functions with `extern`, without `@import("c")`:
  - `Buffer *buffer_new(size_t capacity)`, which returns `NULL` when `capacity` is `0` or allocation fails
  - `void buffer_free(Buffer *buffer)`
  - `int buffer_append(Buffer *buffer, const char *bytes, size_t len)`, which returns `0`, or `-1` without writing anything when the bytes do not fit
  - `size_t buffer_len(const Buffer *buffer)` and `size_t buffer_capacity(const Buffer *buffer)`
  - `const char *buffer_data(const Buffer *buffer)`
  - `void buffer_clear(Buffer *buffer)`
- `Buffer.init(capacity: usize) error{InvalidCapacity, OutOfMemory}!Buffer` returns `error.InvalidCapacity` for `0` without calling C, and `error.OutOfMemory` when `buffer_new` returns `NULL`.
- `deinit(self: *Buffer) void` frees the C buffer.
- `append(self: *Buffer, bytes: []const u8) error{Full}!void` appends `bytes`, or returns `error.Full` and leaves the buffer unchanged.
- `slice(self: *const Buffer) []const u8` returns the stored bytes; the slice stays owned by C and is valid until the buffer next changes.
- `remaining(self: *const Buffer) usize` returns the number of bytes that still fit.
- `clear(self: *Buffer) void` removes every byte.

## Docs

- [opaque](https://ziglang.org/documentation/0.17.1/#opaque)
- [C](https://ziglang.org/documentation/0.17.1/#C)
- [Optional Pointers](https://ziglang.org/documentation/0.17.1/#Optional-Pointers)
- [Mixing Object Files](https://ziglang.org/documentation/0.17.1/#Mixing-Object-Files)
- [struct](https://ziglang.org/documentation/0.17.1/#struct)

## Done When

- `zig build test -Dmodule=12 -Dtask=08` passes.
