# T10: Fixed Point

## Description

Implement signed Q16.16 fixed-point arithmetic on top of `i32`.

## Requirements

- `pub const Fixed = i32;` stores a real number `x` as `x * 65536`.
- `pub const fraction_bits = 16;` is the number of fractional bits of `Fixed`.
- `fromInt(value: i16) Fixed` returns `value` as `Fixed`.
- `toInt(value: Fixed) i16` returns the integer part of `value`, rounded toward negative infinity.
- `fromFloat(value: f64) Fixed` returns the `Fixed` nearest to `value`, with halfway cases rounded away from zero.
  Callers guarantee the result fits in `Fixed`.
- `toFloat(value: Fixed) f64` returns the exact real value of `value`.
- `add(a: Fixed, b: Fixed) Fixed` returns `a + b`, clamped to the `Fixed` range.
- `mul(a: Fixed, b: Fixed) Fixed` returns `a * b` rounded toward negative infinity, clamped to the `Fixed` range.
- `div(a: Fixed, b: Fixed) Fixed` returns `a / b` rounded toward zero. Callers guarantee `b != 0` and that the result
  fits in `Fixed`.
- No function invokes integer-overflow Illegal Behavior for any allowed input.

## Docs

- [Integers](https://ziglang.org/documentation/0.17.1/#Integers)
- [Table of Operators](https://ziglang.org/documentation/0.17.1/#Table-of-Operators)
- [Type Coercion](https://ziglang.org/documentation/0.17.1/#Type-Coercion)
- [Explicit Casts](https://ziglang.org/documentation/0.17.1/#Explicit-Casts)
- [@intCast](https://ziglang.org/documentation/0.17.1/#intCast)
- [@floatFromInt](https://ziglang.org/documentation/0.17.1/#floatFromInt)
- [@round](https://ziglang.org/documentation/0.17.1/#round)
- [@divTrunc](https://ziglang.org/documentation/0.17.1/#divTrunc)
- [@min](https://ziglang.org/documentation/0.17.1/#min)
- [@max](https://ziglang.org/documentation/0.17.1/#max)

## Done When

- `zig build test -Dmodule=01 -Dtask=10` passes.
