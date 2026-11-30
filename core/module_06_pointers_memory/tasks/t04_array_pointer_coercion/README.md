# T04: Array Pointer Coercion

## Description

Convert between arrays, pointers to arrays, slices and many-item pointers.

## Requirements

- `sumArray(array: *const [4]i32) i32` returns the sum of the four elements. Callers guarantee no overflow.
- `zeroArray(array: *[8]u8) void` sets every element of `array` to `0`.
- `asSlice(array: *[4]i32) []i32` returns a slice of all four elements that shares memory with `array`.
- `firstThree(items: []const u8) *const [3]u8` returns a pointer to the first three elements of `items`. Callers guarantee `items.len >= 3`.
- `dataPointer(items: []const u16) [*]const u16` returns the many-item pointer to the first element of `items`.
- `copyArray(array: *const [4]i32) [4]i32` returns a copy of the array that does not share memory with `array`.

## Docs

- [Arrays](https://ziglang.org/documentation/0.17.1/#Arrays)
- [Pointers](https://ziglang.org/documentation/0.17.1/#Pointers)
- [Slices](https://ziglang.org/documentation/0.17.1/#Slices)
- [Type Coercion: Slices, Arrays and Pointers](https://ziglang.org/documentation/0.17.1/#Type-Coercion-Slices-Arrays-and-Pointers)
- [@memset](https://ziglang.org/documentation/0.17.1/#memset)

## Done When

- `zig build test -Dmodule=06 -Dtask=04` passes.
