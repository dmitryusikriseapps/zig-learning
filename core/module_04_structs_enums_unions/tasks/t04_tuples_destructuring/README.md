# T04: Tuples and Destructuring

## Description

Return several values at once as tuples and accept tuples as parameters.

## Requirements

- `swap(pair: struct { u8, u8 }) struct { u8, u8 }` returns the two elements in reverse order.
- `sortPair(a: i32, b: i32) struct { i32, i32 }` returns `a` and `b` in ascending order.
- `splitDuration(total_seconds: u32) struct { u32, u6, u6 }` returns hours, minutes (`0`–`59`) and seconds (`0`–`59`).
- `joinDuration(parts: struct { u32, u6, u6 }) u64` returns the total number of seconds of hours, minutes and seconds, without overflowing. Callers guarantee minutes and seconds are below `60`.
- `minMax(values: []const i32) error{Empty}!struct { i32, i32 }` returns the smallest and largest element.
- `minMax` returns `error.Empty` for an empty slice.

## Docs

- [Tuples](https://ziglang.org/documentation/0.17.1/#Tuples)
- [Destructuring](https://ziglang.org/documentation/0.17.1/#Destructuring)
- [Destructuring Tuples](https://ziglang.org/documentation/0.17.1/#Destructuring-Tuples)
- [Anonymous Struct Literals](https://ziglang.org/documentation/0.17.1/#Anonymous-Struct-Literals)

## Done When

- `zig build test -Dmodule=04 -Dtask=04` passes.
