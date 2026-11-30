# T08: Compile Errors

## Description

Reject unsupported types and parameters at compile time with custom error messages.

## Requirements

- `midpoint(comptime T: type, a: T, b: T) T` returns `(a + b) / 2` rounded down without overflowing. `T` must be `u8`, `u16`, `u32`, `u64` or `usize`; any other `T` is a compile error.
- `average(comptime T: type, values: []const T) T` returns the arithmetic mean of `values`, or `0` for an empty slice. `T` must be `f32` or `f64`; any other `T` is a compile error.
- `wrapIndex(comptime size: usize, index: usize) usize` returns `index % size`. `size` must be a power of two; any other `size`, including `0`, is a compile error.
- `divideBy(comptime divisor: u32, value: u32) u32` returns `value / divisor` rounded down. `divisor == 0` is a compile error.
- Every compile error message names the rejected type or value.

## Docs

- [@compileError](https://ziglang.org/documentation/0.17.1/#compileError)
- [Compile-Time Parameters](https://ziglang.org/documentation/0.17.1/#Compile-Time-Parameters)
- [Compile-Time Expressions](https://ziglang.org/documentation/0.17.1/#Compile-Time-Expressions)
- [switch](https://ziglang.org/documentation/0.17.1/#switch)
- [@typeName](https://ziglang.org/documentation/0.17.1/#typeName)
- [std.math.isPowerOfTwo](https://ziglang.org/documentation/0.17.1/std/#std.math.isPowerOfTwo)
- [std.fmt.comptimePrint](https://ziglang.org/documentation/0.17.1/std/#std.fmt.comptimePrint)

## Done When

- `zig build test -Dmodule=08 -Dtask=08` passes.
