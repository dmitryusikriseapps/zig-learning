# T03: Slice Windows

## Description

Take sub-slices of a slice, compute sliding-window sums into a caller buffer and rotate a slice in place.

## Requirements

- `firstN(items: []const i32, n: usize) []const i32` returns the first `n` elements of `items`, or all of `items` when `n > items.len`.
- `lastN(items: []const i32, n: usize) []const i32` returns the last `n` elements of `items`, or all of `items` when `n > items.len`.
- `windowSums(items: []const i32, width: usize, out: []i32) []i32` writes the sum of every window of `width` consecutive elements, in order, into `out` and returns the written part of `out`; it returns an empty slice when `width > items.len`.
- `maxWindowStart(items: []const i32, width: usize) usize` returns the start index of the window of `width` consecutive elements with the largest sum; ties return the smallest index.
- `rotateLeft(items: []i32, amount: usize) void` moves every element `amount` positions to the left in place, wrapping around; `amount` may exceed `items.len`, and an empty `items` is left unchanged.
- Returned slices point into `items` or `out`; nothing is copied except into `out`.
- Callers guarantee `width >= 1`, `out.len >= items.len - width + 1` whenever `width <= items.len`, `width <= items.len` for `maxWindowStart`, and that no sum overflows `i32`.

## Docs

- [Slices](https://ziglang.org/documentation/0.17.1/#Slices)
- [Slicing by Length](https://ziglang.org/documentation/0.17.1/#Slicing-by-Length)
- [Arrays](https://ziglang.org/documentation/0.17.1/#Arrays)
- [Index out of Bounds](https://ziglang.org/documentation/0.17.1/#Index-out-of-Bounds)
- [std.mem.reverse](https://ziglang.org/documentation/0.17.1/std/#std.mem.reverse)

## Done When

- `zig build test -Dmodule=05 -Dtask=03` passes.
