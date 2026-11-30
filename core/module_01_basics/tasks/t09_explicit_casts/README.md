# T09: Explicit Casts

## Description

Convert between integer, float and boolean representations with the cast builtins.

## Requirements

- `lowByte(value: u32) u8` returns the least significant byte of `value`.
- `narrow(value: u64) u16` returns `value` as `u16`. Callers guarantee `value` fits in `u16`.
- `asSigned(value: u16) i16` returns the `i16` with the same bit pattern as `value`.
- `floatBits(value: f32) u32` returns the IEEE-754 bit pattern of `value`.
- `fromFloatBits(bits: u32) f32` returns the `f32` whose IEEE-754 bit pattern is `bits`.
- `boolToBit(flag: bool) u1` returns `1` for `true` and `0` for `false`.
- `countTrue(a: bool, b: bool, c: bool) u2` returns the number of `true` arguments.

## Docs

- [Casting](https://ziglang.org/documentation/0.17.1/#Casting)
- [Explicit Casts](https://ziglang.org/documentation/0.17.1/#Explicit-Casts)
- [Type Coercion](https://ziglang.org/documentation/0.17.1/#Type-Coercion)
- [@truncate](https://ziglang.org/documentation/0.17.1/#truncate)
- [@intCast](https://ziglang.org/documentation/0.17.1/#intCast)
- [@bitCast](https://ziglang.org/documentation/0.17.1/#bitCast)
- [@intFromBool](https://ziglang.org/documentation/0.17.1/#intFromBool)
- [@as](https://ziglang.org/documentation/0.17.1/#as)

## Done When

- `zig build test -Dmodule=01 -Dtask=09` passes.
