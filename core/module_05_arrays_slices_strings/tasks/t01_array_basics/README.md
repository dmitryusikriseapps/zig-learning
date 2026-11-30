# T01: Array Basics

## Description

Sum, reverse, concatenate and fill fixed-size arrays that are passed and returned by value.

## Requirements

- `sum(values: [5]i32) i32` returns the sum of all elements of `values`.
- `reversed(values: [4]u8) [4]u8` returns a new array with the elements of `values` in reverse order; `values` is unchanged.
- `concat(a: [2]u16, b: [3]u16) [5]u16` returns the elements of `a` followed by the elements of `b`.
- `filled(value: u8) [8]u8` returns an array whose 8 elements all equal `value`.
- `countEqual(values: [6]u8, needle: u8) usize` returns the number of elements equal to `needle`.
- `isPalindrome(values: [5]u8) bool` returns whether `values` reads the same forwards and backwards.
- Callers guarantee that `sum` does not overflow `i32`.

## Docs

- [Arrays](https://ziglang.org/documentation/0.17.1/#Arrays)
- [Table of Operators](https://ziglang.org/documentation/0.17.1/#Table-of-Operators)
- [Pass-by-value Parameters](https://ziglang.org/documentation/0.17.1/#Pass-by-value-Parameters)
- [@splat](https://ziglang.org/documentation/0.17.1/#splat)
- [for](https://ziglang.org/documentation/0.17.1/#for)

## Done When

- `zig build test -Dmodule=05 -Dtask=01` passes.
