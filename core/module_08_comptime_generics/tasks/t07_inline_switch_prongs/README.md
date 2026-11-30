# T07: Inline Switch Prongs

## Description

Turn runtime enum tags and union payloads into compile-time values with inline switch prongs.

## Requirements

- `Width` is `enum { byte, half, word, double }`, and `width_types` is `[_]type{ u8, u16, u32, u64 }`, indexed by the tag value of a `Width`.
- `maxForWidth(width: Width) u64` returns the largest value of the integer type that `width` selects from `width_types`.
- `truncateTo(width: Width, value: u64) u64` returns the low bits of `value` that fit in the type `width` selects from `width_types`.
- `Value` is `union(enum) { int: i64, uint: u64, float: f64, boolean: bool }`.
- `isZero(value: Value) bool` returns whether a numeric payload equals `0`, or whether a `boolean` payload is `false`.
- `toF64(value: Value) f64` returns a numeric payload as `f64`, and a `boolean` payload as `1` or `0`.
- `int` and `uint` payloads are handled by one shared prong in both `isZero` and `toF64`.

## Docs

- [Inline Switch Prongs](https://ziglang.org/documentation/0.17.1/#Inline-Switch-Prongs)
- [switch](https://ziglang.org/documentation/0.17.1/#switch)
- [Tagged union](https://ziglang.org/documentation/0.17.1/#Tagged-union)
- [@backingInt](https://ziglang.org/documentation/0.17.1/#backingInt)
- [@floatFromInt](https://ziglang.org/documentation/0.17.1/#floatFromInt)
- [std.math.maxInt](https://ziglang.org/documentation/0.17.1/std/#std.math.maxInt)

## Done When

- `zig build test -Dmodule=08 -Dtask=07` passes.
