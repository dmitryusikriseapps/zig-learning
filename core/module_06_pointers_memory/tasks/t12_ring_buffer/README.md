# T12: Ring Buffer

## Description

Implement a fixed-capacity byte queue that stores its data in a caller-provided buffer and wraps
around its end.

## Requirements

- `RingBuffer` has the fields `storage: []u8`, `start: usize` (index of the oldest byte) and
  `len: usize` (number of stored bytes).
- `RingBuffer.init(storage: []u8) RingBuffer` returns an empty ring that uses `storage` and never
  copies or frees it.
- `capacity(self: *const RingBuffer) usize` returns `storage.len`.
- `count(self: *const RingBuffer) usize` returns the number of stored bytes.
- `push(self: *RingBuffer, byte: u8) error{Full}!void` appends `byte`, or returns `error.Full` when
  the ring is full.
- `pop(self: *RingBuffer) ?u8` removes and returns the oldest byte, or returns `null` when the ring
  is empty.
- `peek(self: *RingBuffer) ?*u8` returns a pointer into `storage` at the oldest byte, or `null` when
  the ring is empty.
- `write(self: *RingBuffer, bytes: []const u8) usize` appends as many leading bytes of `bytes` as
  fit and returns how many were appended.
- `read(self: *RingBuffer, out: []u8) []u8` removes up to `out.len` oldest bytes into `out` and
  returns the filled prefix of `out`.
- `firstChunk(self: *const RingBuffer) []const u8` returns the slice of `storage` holding the oldest
  stored bytes up to the end of `storage` or of the stored data, whichever comes first.
- A ring with zero capacity is valid: it is always both empty and full.

## Docs

- [Slices](https://ziglang.org/documentation/0.17.1/#Slices)
- [Pointers](https://ziglang.org/documentation/0.17.1/#Pointers)
- [Lifetime and Ownership](https://ziglang.org/documentation/0.17.1/#Lifetime-and-Ownership)
- [Optional Pointers](https://ziglang.org/documentation/0.17.1/#Optional-Pointers)
- [Errors](https://ziglang.org/documentation/0.17.1/#Errors)
- [@memcpy](https://ziglang.org/documentation/0.17.1/#memcpy)
- [@mod](https://ziglang.org/documentation/0.17.1/#mod)

## Done When

- `zig build test -Dmodule=06 -Dtask=12` passes.
