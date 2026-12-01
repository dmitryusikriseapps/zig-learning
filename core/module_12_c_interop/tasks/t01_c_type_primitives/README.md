# T01: C Type Primitives

## Description

Measure C types on the compilation target, convert Zig integers to C integer types with range checks, and compare C type sizes across targets.

## Requirements

- `CSizes` holds the byte sizes of C `short`, `int`, `long`, `long long` and of a pointer.
- `hostSizes() CSizes` returns the sizes for the target the code is compiled for, taken from `c_short`, `c_int`, `c_long`, `c_longlong` and `*anyopaque`.
- `toCInt(value: i64) error{Overflow}!c_int` returns `value` as a `c_int`, or `error.Overflow` when it does not fit.
- `toCULong(value: i128) error{Overflow}!c_ulong` returns `value` as a `c_ulong`, or `error.Overflow` when it is negative or too large.
- `fitsInCLong(target: *const std.Target, value: i64) bool` returns whether `value` fits in a C `long` on `target`. A target without a C ABI returns `false`.
- `charPromotion(target: *const std.Target, byte: u8) ?c_int` returns the value a C `char` holding `byte` has after promotion to `int` on `target`: `byte` itself where `char` is unsigned, and `byte` reinterpreted as a two's complement `i8` where it is signed. A target without a C ABI returns `null`.
- `hostCharPromotion(byte: u8) c_int` returns the same value for the compilation target, computed through `c_char`.

## Docs

- [C Type Primitives](https://ziglang.org/documentation/0.17.1/#C-Type-Primitives)
- [Primitive Types](https://ziglang.org/documentation/0.17.1/#Primitive-Types)
- [Targets](https://ziglang.org/documentation/0.17.1/#Targets)
- [@sizeOf](https://ziglang.org/documentation/0.17.1/#sizeOf)
- [@bitCast](https://ziglang.org/documentation/0.17.1/#bitCast)
- [std.math.cast](https://ziglang.org/documentation/0.17.1/std/#std.math.cast)
- [std.Target.cTypeBitSize](https://ziglang.org/documentation/0.17.1/std/#std.Target.cTypeBitSize)
- [std.Target.cCharSignedness](https://ziglang.org/documentation/0.17.1/std/#std.Target.cCharSignedness)
- [std.Target.CType](https://ziglang.org/documentation/0.17.1/std/#std.Target.CType)

## Done When

- `zig build test -Dmodule=12 -Dtask=01` passes.
