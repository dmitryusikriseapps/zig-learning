# T07: Lifetime and Ownership

## Description

Return results through caller-owned memory instead of pointers to local variables.

## Requirements

- `divMod(a: u32, b: u32, quotient: *u32, remainder: *u32) void` stores `a / b` in `quotient` and `a % b` in `remainder`. Callers guarantee `b != 0`.
- `minMax(items: []const i32, min_out: *i32, max_out: *i32) bool` stores the smallest and largest element and returns `true`; for an empty slice it returns `false` and leaves both outputs unchanged.
- `formatDecimal(value: u32, buffer: *[10]u8) []const u8` writes the decimal digits of `value` into `buffer` and returns the slice of `buffer` holding them, without leading zeros (`0` is `"0"`).
- `longerOf(a: []const u8, b: []const u8) []const u8` returns whichever of `a` or `b` is longer, `a` on a tie, without copying.
- No function returns a pointer or slice to its own local variables.

## Docs

- [Lifetime and Ownership](https://ziglang.org/documentation/0.17.1/#Lifetime-and-Ownership)
- [Where are the bytes?](https://ziglang.org/documentation/0.17.1/#Where-are-the-bytes)
- [Memory](https://ziglang.org/documentation/0.17.1/#Memory)
- [Pointers](https://ziglang.org/documentation/0.17.1/#Pointers)
- [Slices](https://ziglang.org/documentation/0.17.1/#Slices)

## Done When

- `zig build test -Dmodule=06 -Dtask=07` passes.
