# T01: Comptime Parameters

## Description

Write functions whose types, array lengths and exponents are compile-time parameters.

## Requirements

- `maxOf(comptime T: type, a: T, b: T) T` returns the larger of `a` and `b` for any integer or float type `T`.
- `power(comptime exponent: u8, base: i64) i64` returns `base` raised to `exponent`; `power(0, x)` is `1`. Callers guarantee the result fits in `i64`.
- `bitMask(comptime T: type, comptime width: u16) T` returns a value of the unsigned integer type `T` with its lowest `width` bits set. `width == 0` returns `0`; `width` equal to the bit size of `T` returns all bits set. Callers guarantee `width` does not exceed the bit size of `T`.
- `fill(comptime T: type, comptime n: usize, value: T) [n]T` returns an array of `n` copies of `value`.
- `sumArray(comptime n: usize, values: [n]i32) i64` returns the sum of `values` without overflowing.

## Docs

- [Compile-Time Parameters](https://ziglang.org/documentation/0.17.1/#Compile-Time-Parameters)
- [comptime](https://ziglang.org/documentation/0.17.1/#comptime)
- [inline while](https://ziglang.org/documentation/0.17.1/#inline-while)
- [Arrays](https://ziglang.org/documentation/0.17.1/#Arrays)
- [@bitSizeOf](https://ziglang.org/documentation/0.17.1/#bitSizeOf)

## Done When

- `zig build test -Dmodule=08 -Dtask=01` passes.
