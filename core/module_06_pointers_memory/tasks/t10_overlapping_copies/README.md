# T10: Overlapping Copies

## Description

Shift, move and rotate data inside one buffer, where the source and destination of a copy overlap.

## Requirements

- `insertAt(buffer: []u8, len: usize, index: usize, bytes: []const u8) error{NoSpace}!usize` inserts
  `bytes` at `index` into the text `buffer[0..len]`, shifting `buffer[index..len]` right by
  `bytes.len`, and returns the new length. When the result does not fit in `buffer`, it returns
  `error.NoSpace` and leaves `buffer` unchanged. Bytes past the new length are unchanged. Callers
  guarantee `index <= len <= buffer.len` and that `bytes` does not overlap `buffer`.
- `removeRange(buffer: []u8, len: usize, start: usize, count: usize) usize` removes the `count`
  bytes at `start` from the text `buffer[0..len]`, shifting the bytes after them left, and returns
  the new length. Bytes from the new length up to `len` are unspecified; bytes past `len` are
  unchanged. Callers guarantee `start + count <= len <= buffer.len`.
- `moveWithin(items: []i32, from: usize, to: usize, count: usize) void` copies
  `items[from..][0..count]` to `items[to..][0..count]` as if through a temporary copy: the
  destination ends up holding the original source items even when the ranges overlap. Items outside
  the destination keep their values. Callers guarantee both ranges are in bounds.
- `rotateRight(items: []u8, amount: usize, scratch: []u8) void` moves every item
  `amount % items.len` positions to the right; items pushed past the end wrap around to the front.
  It uses `scratch` as its only temporary storage. Callers guarantee
  `scratch.len >= amount % items.len` and that `scratch` does not overlap `items`. An empty `items`
  is valid and does nothing.
- `GapBuffer` has the fields `storage: []u8`, `gap_start: usize` and `gap_end: usize`. The text
  before the cursor is `storage[0..gap_start]`, the text after it is `storage[gap_end..]`, and the
  cursor is at text index `gap_start`.
- `GapBuffer.init(storage: []u8) GapBuffer` returns an empty buffer whose gap covers all of
  `storage`, and never copies or frees `storage`.
- `len(self: *const GapBuffer) usize` returns the number of text bytes.
- `insert(self: *GapBuffer, bytes: []const u8) error{NoSpace}!void` inserts `bytes` at the cursor
  and moves the cursor past them. When they do not fit in the gap, it returns `error.NoSpace` and
  changes nothing.
- `deleteBefore(self: *GapBuffer, count: usize) usize` deletes up to `count` bytes before the cursor
  and returns how many it deleted.
- `moveCursor(self: *GapBuffer, position: usize) void` moves the cursor to text index `position` by
  moving the bytes between the old and the new cursor to the other side of the gap. The text does
  not change. Callers guarantee `position <= len()`.
- `copyText(self: *const GapBuffer, out: []u8) []u8` copies the text into `out` and returns the
  filled prefix of `out`. Callers guarantee `out.len >= len()`.
- Copies whose ranges may overlap use `@memmove`. `@memcpy` with overlapping arguments is Illegal
  Behavior (Debug and ReleaseSafe panic with `@memcpy arguments alias`), and a plain forward loop
  overwrites source items before reading them when the destination starts after the source.
  `std.mem.copyForwards` and `std.mem.copyBackwards` still exist in 0.17.1, but are deprecated in
  favor of `@memmove`.

## Docs

- [@memmove](https://ziglang.org/documentation/0.17.1/#memmove)
- [@memcpy](https://ziglang.org/documentation/0.17.1/#memcpy)
- [Illegal Behavior](https://ziglang.org/documentation/0.17.1/#Illegal-Behavior)
- [Slices](https://ziglang.org/documentation/0.17.1/#Slices)
- [Slicing by Length](https://ziglang.org/documentation/0.17.1/#Slicing-by-Length)
- [Errors](https://ziglang.org/documentation/0.17.1/#Errors)
- [std.mem.copyForwards](https://ziglang.org/documentation/0.17.1/std/#std.mem.copyForwards)
- [std.mem.copyBackwards](https://ziglang.org/documentation/0.17.1/std/#std.mem.copyBackwards)

## Done When

- `zig build test -Dmodule=06 -Dtask=10` passes.
