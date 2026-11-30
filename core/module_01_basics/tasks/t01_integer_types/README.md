# T01: Integer Types

## Description

Return the bounds and sizes of fixed-width and arbitrary-width integer types.

## Requirements

- `maxU3() u3` returns the largest `u3` value: `7`.
- `minI7() i7` returns the smallest `i7` value: `-64`.
- `maxU48() u48` returns the largest `u48` value: `0xFFFF_FFFF_FFFF`.
- `minI64() i64` returns the smallest `i64` value: `-9_223_372_036_854_775_808`.
- `byteSizeOfU24() usize` returns the number of bytes a `u24` occupies in memory: `4`.
- `bitSizeOfU24() usize` returns the number of bits of a `u24`: `24`.
- Every value is computed from the type, not written as a literal.

## Docs

- [Integers](https://ziglang.org/documentation/0.17.1/#Integers)
- [Primitive Types](https://ziglang.org/documentation/0.17.1/#Primitive-Types)
- [Integer Literals](https://ziglang.org/documentation/0.17.1/#Integer-Literals)
- [@sizeOf](https://ziglang.org/documentation/0.17.1/#sizeOf)
- [@bitSizeOf](https://ziglang.org/documentation/0.17.1/#bitSizeOf)
- [std.math.maxInt](https://ziglang.org/documentation/0.17.1/std/#std.math.maxInt)
- [std.math.minInt](https://ziglang.org/documentation/0.17.1/std/#std.math.minInt)

## Done When

- `zig build test -Dmodule=01 -Dtask=01` passes.
