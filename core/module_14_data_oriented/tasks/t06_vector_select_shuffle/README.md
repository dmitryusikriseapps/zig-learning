# T06: Vector Select and Shuffle

## Description

Replace per-element branches with `@select` and rearrange vector elements with `@shuffle`.

## Requirements

- `threshold(pixels: []u8, level: u8) void` sets every byte that is at least `level` to `255` and every other byte to `0`, in place. Full chunks of 16 bytes are handled as `@Vector(16, u8)` with `@select`, the tail one by one.
- `clampAll(values: []i32, low: i32, high: i32) void` limits every element to `low...high` in place. Full chunks of 8 elements use `@select`, the tail one by one. Callers guarantee `low <= high`.
- `absDiff(a: []const u8, b: []const u8, out: []u8) error{LengthMismatch}!void` writes `|a[i] - b[i]|` into `out[i]`. Full chunks of 16 bytes use `@select` to choose between `a - b` and `b - a`, the tail one by one. It returns `error.LengthMismatch` and writes nothing unless `a`, `b` and `out` all have the same length.
- `reverse4(v: @Vector(4, u32)) @Vector(4, u32)` returns the elements in reverse order.
- `interleave(a: @Vector(4, u16), b: @Vector(4, u16)) @Vector(8, u16)` returns `a[0], b[0], a[1], b[1], a[2], b[2], a[3], b[3]` from a single `@shuffle` of `a` and `b`.
- `rotateLeft(v: @Vector(8, u8), comptime n: u3) @Vector(8, u8)` returns the vector whose element `i` is element `(i + n) % 8` of `v`. The shuffle mask is computed at compile time from `n`.
- `swapRedBlue(pixels: [][4]u8) void` turns every RGBA pixel into BGRA in place by swapping its first and third byte with `@shuffle`.

## Docs

- [Vectors](https://ziglang.org/documentation/0.17.1/#Vectors)
- [@select](https://ziglang.org/documentation/0.17.1/#select)
- [@shuffle](https://ziglang.org/documentation/0.17.1/#shuffle)
- [@splat](https://ziglang.org/documentation/0.17.1/#splat)
- [Table of Operators](https://ziglang.org/documentation/0.17.1/#Table-of-Operators)
- [Compile-Time Expressions](https://ziglang.org/documentation/0.17.1/#Compile-Time-Expressions)

## Done When

- `zig build test -Dmodule=14 -Dtask=06` passes.
