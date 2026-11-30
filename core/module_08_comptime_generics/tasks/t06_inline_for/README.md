# T06: Inline For

## Description

Unroll loops over tuples and arrays of types whose elements must be known at compile time.

## Requirements

- `smallestSignedBits(value: i64) u7` returns the bit size of the first type in `i8`, `i16`, `i32`, `i64` that can hold `value`.
- `maxOfAll(values: anytype) i64` returns the largest element of a non-empty tuple of integers whose types may differ. Callers guarantee every element fits in `i64`.
- `compose(functions: anytype, input: i32) i32` applies each `fn (i32) i32` in the tuple `functions` from first to last, starting with `input`; an empty tuple returns `input`.
- `concatAll(buffer: []u8, parts: anytype) error{NoSpaceLeft}![]u8` copies every string in the tuple `parts` into `buffer` in order and returns the written prefix of `buffer`. Parts may be string literals or `[]const u8` values.
- `concatAll` returns `error.NoSpaceLeft` when the parts do not fit in `buffer`; the contents of `buffer` are then unspecified.

## Docs

- [inline for](https://ziglang.org/documentation/0.17.1/#inline-for)
- [Tuples](https://ziglang.org/documentation/0.17.1/#Tuples)
- [Anonymous Struct Literals](https://ziglang.org/documentation/0.17.1/#Anonymous-Struct-Literals)
- [Function Parameter Type Inference](https://ziglang.org/documentation/0.17.1/#Function-Parameter-Type-Inference)
- [@memcpy](https://ziglang.org/documentation/0.17.1/#memcpy)
- [std.math.minInt](https://ziglang.org/documentation/0.17.1/std/#std.math.minInt)
- [std.math.maxInt](https://ziglang.org/documentation/0.17.1/std/#std.math.maxInt)

## Done When

- `zig build test -Dmodule=08 -Dtask=06` passes.
