# T05: Vector Math

## Description

Process slices in fixed-width SIMD chunks with `@Vector`, `@splat` and `@reduce`, and handle the remaining tail one element at a time.

## Requirements

- `lanes` is `8`.
- Every function loads full chunks of `lanes` elements (16 for `countEqual`) as vectors, does the work on the vectors, and handles the remaining tail elements one by one. Slices of any length are allowed, including `0`.
- `sum(values: []const i32) i64` returns the sum of `values`. It never overflows: each chunk is widened to `@Vector(lanes, i64)` before it is added.
- `dot(a: []const f32, b: []const f32) error{LengthMismatch}!f32` returns the sum of `a[i] * b[i]`, or `error.LengthMismatch` when the lengths differ.
- `scale(values: []f32, factor: f32) void` multiplies every element by `factor` in place.
- `maxValue(values: []const i32) ?i32` returns the largest element, or `null` for an empty slice.
- `countEqual(bytes: []const u8, needle: u8) usize` returns the number of bytes equal to `needle`. Each chunk of 16 bytes is compared at once, and the resulting `@Vector(16, bool)` is turned into a `u16` mask whose set bits are counted.
- `allBelow(values: []const u32, limit: u32) bool` returns whether every element is less than `limit`; an empty slice returns `true`.

## Docs

- [Vectors](https://ziglang.org/documentation/0.17.1/#Vectors)
- [@Vector](https://ziglang.org/documentation/0.17.1/#Vector)
- [@splat](https://ziglang.org/documentation/0.17.1/#splat)
- [@reduce](https://ziglang.org/documentation/0.17.1/#reduce)
- [@bitCast](https://ziglang.org/documentation/0.17.1/#bitCast)
- [@popCount](https://ziglang.org/documentation/0.17.1/#popCount)
- [Slicing by Length](https://ziglang.org/documentation/0.17.1/#Slicing-by-Length)
- [std.lang.ReduceOp](https://ziglang.org/documentation/0.17.1/std/#std.lang.ReduceOp)

## Done When

- `zig build test -Dmodule=14 -Dtask=05` passes.
