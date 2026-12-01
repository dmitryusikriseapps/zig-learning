# T03: Float Bits

## Description

Take single-precision floats apart and build them again by reinterpreting their bits as a packed struct with `@bitCast`.

## Requirements

- `F32Bits` is `packed struct(u32)` with the fields `mantissa: u23`, `exponent: u8`, `negative: bool` in this order, so the mantissa is the lowest 23 bits and `negative` is the highest bit.
- `Class` is an enum with the tags `zero`, `subnormal`, `normal`, `infinite`, `nan`.
- `toBits(value: f32) F32Bits` returns the fields of `value`, and `fromBits(bits: F32Bits) f32` returns the float with the fields `bits`. Both reinterpret the bits with `@bitCast` and no arithmetic.
- `classify(value: f32) Class` reads only the fields: exponent `0` is `zero` with mantissa `0`, otherwise `subnormal`; exponent `255` is `infinite` with mantissa `0`, otherwise `nan`; any other exponent is `normal`. The sign does not matter.
- `negate(value: f32) f32` returns `value` with only the sign bit flipped. This also applies to zeros, infinities and NaNs.
- `scaleByPowerOfTwo(value: f32, n: i16) ?f32` returns `value * 2^n` by changing only the exponent field. It returns `null` when `value` is not normal, or when the new exponent field would fall outside `1...254`.
- `nextUp(value: f32) f32` returns the smallest float greater than `value`:
  - `0.0` and `-0.0` give the smallest positive subnormal.
  - Other finite values step their bits, read as `u32`, by one: up for positive values, down for negative values. So the largest finite value gives positive infinity, and the smallest negative subnormal gives `-0.0`.
  - Negative infinity gives the lowest finite value, positive infinity gives itself, and a NaN gives itself.

## Docs

- [packed struct](https://ziglang.org/documentation/0.17.1/#packed-struct)
- [@bitCast](https://ziglang.org/documentation/0.17.1/#bitCast)
- [@bitOffsetOf](https://ziglang.org/documentation/0.17.1/#bitOffsetOf)
- [Floats](https://ziglang.org/documentation/0.17.1/#Floats)
- [switch](https://ziglang.org/documentation/0.17.1/#switch)
- [std.math.floatTrueMin](https://ziglang.org/documentation/0.17.1/std/#std.math.floatTrueMin)

## Done When

- `zig build test -Dmodule=14 -Dtask=03` passes.
