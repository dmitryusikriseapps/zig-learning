# T05: For Multiple Objects

## Description

Walk several sequences in lockstep and use index captures in `for` loops.

## Requirements

- `dotProduct(a: []const i32, b: []const i32) i64` returns the sum of `a[i] * b[i]` over all indices, or `0` for empty inputs, without overflowing. Callers guarantee `a.len == b.len`.
- `hammingDistance(a: []const u8, b: []const u8) usize` returns the number of positions where `a` and `b` differ. Callers guarantee `a.len == b.len`.
- `weightedSum(values: []const u32) u64` returns the sum of `values[i] * (i + 1)`, or `0` for an empty input.
- `indexOfMax(values: []const i32) usize` returns the index of the first occurrence of the largest value. Callers guarantee `values.len > 0`.
- `countIncreases(values: []const i32) usize` returns the number of indices `i >= 1` where `values[i] > values[i - 1]`.

## Docs

- [for](https://ziglang.org/documentation/0.17.1/#for)
- [Slices](https://ziglang.org/documentation/0.17.1/#Slices)
- [Type Coercion](https://ziglang.org/documentation/0.17.1/#Type-Coercion)

## Done When

- `zig build test -Dmodule=02 -Dtask=05` passes.
