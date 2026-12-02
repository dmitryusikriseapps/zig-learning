# T08: Floats

## Description

Convert temperatures, average integers and round values with floating-point types.

## Requirements

- `celsiusToFahrenheit(celsius: f32) f32` returns `celsius * 9 / 5 + 32`.
- `mean3(a: i32, b: i32, c: i32) f64` returns the arithmetic mean of `a`, `b` and `c`, exact for every `i32` input up to
  `f64` rounding.
- `roundToInt(value: f64) i64` returns `value` rounded to the nearest integer, with halfway cases rounded away from
  zero. Callers guarantee the result fits in `i64`.
- `fractionalPart(value: f64) f64` returns `value` minus its integer part; a non-zero result has the sign of `value`.
- `isNotANumber(value: f64) bool` returns whether `value` is NaN.
- `toHalf(value: f64) f16` returns the `f16` nearest to `value`; values beyond the `f16` range become infinity with the
  sign of `value`.

## Docs

- [Floats](https://ziglang.org/documentation/0.17.1/#Floats)
- [Float Literals](https://ziglang.org/documentation/0.17.1/#Float-Literals)
- [Floating Point Operations](https://ziglang.org/documentation/0.17.1/#Floating-Point-Operations)
- [@floatFromInt](https://ziglang.org/documentation/0.17.1/#floatFromInt)
- [@floatCast](https://ziglang.org/documentation/0.17.1/#floatCast)
- [@round](https://ziglang.org/documentation/0.17.1/#round)
- [@trunc](https://ziglang.org/documentation/0.17.1/#trunc)
- [std.math.isNan](https://ziglang.org/documentation/0.17.1/std/#std.math.isNan)

## Done When

- `zig build test -Dmodule=01 -Dtask=08` passes.
