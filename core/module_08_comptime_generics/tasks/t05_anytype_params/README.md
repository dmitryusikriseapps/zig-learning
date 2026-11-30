# T05: Anytype Parameters

## Description

Write functions whose parameter types are inferred from the arguments at each call site.

## Requirements

- `largest(a: anytype, b: @TypeOf(a)) @TypeOf(a)` returns the larger of two integers or floats.
- `clampTo(value: anytype, low: @TypeOf(value), high: @TypeOf(value)) @TypeOf(value)` returns `value` limited to `[low, high]`. Callers guarantee `low <= high`.
- `swap(a: anytype, b: @TypeOf(a)) void` exchanges the values that the single-item pointers `a` and `b` point to.
- `total(items: anytype) i64` returns the sum of an array, a pointer to an array or a slice of integers. Callers guarantee every element and the sum fit in `i64`; an empty input returns `0`.
- `countMatches(items: anytype, needle: anytype) usize` returns how many elements of an array, pointer to an array or slice compare equal to `needle` with `==`.
- No function names a concrete element type.

## Docs

- [Function Parameter Type Inference](https://ziglang.org/documentation/0.17.1/#Function-Parameter-Type-Inference)
- [@TypeOf](https://ziglang.org/documentation/0.17.1/#TypeOf)
- [for](https://ziglang.org/documentation/0.17.1/#for)
- [Pointers](https://ziglang.org/documentation/0.17.1/#Pointers)
- [Type Coercion](https://ziglang.org/documentation/0.17.1/#Type-Coercion)

## Done When

- `zig build test -Dmodule=08 -Dtask=05` passes.
