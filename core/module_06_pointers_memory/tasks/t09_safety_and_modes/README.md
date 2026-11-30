# T09: Safety and Build Modes

## Description

Inspect the optimization mode and replace operations that could invoke Illegal Behavior with checked versions.

## Requirements

- `currentMode() std.lang.Optimize` returns the optimization mode the code is compiled with.
- `safetyEnabled() bool` returns whether the current optimization mode enables runtime safety checks.
- `modeName(mode: std.lang.Optimize) []const u8` returns `"Debug"`, `"ReleaseSafe"`, `"ReleaseFast"` or `"ReleaseSmall"`.
- `checkedIndex(items: []const u8, index: usize) ?u8` returns `items[index]`, or `null` when `index` is out of bounds.
- `checkedNarrow(value: i64) ?u8` returns `value` as `u8`, or `null` when it does not fit.
- `checkedDivide(a: i32, b: i32) ?i32` returns `a / b` rounded toward zero, or `null` when `b == 0` or the result does not fit in `i32`.
- No function invokes Illegal Behavior for any input.

## Docs

- [Illegal Behavior](https://ziglang.org/documentation/0.17.1/#Illegal-Behavior)
- [Optimization Mode](https://ziglang.org/documentation/0.17.1/#Optimization-Mode)
- [Index out of Bounds](https://ziglang.org/documentation/0.17.1/#Index-out-of-Bounds)
- [Integer Overflow](https://ziglang.org/documentation/0.17.1/#Integer-Overflow)
- [Division by Zero](https://ziglang.org/documentation/0.17.1/#Division-by-Zero)
- [Compile Variables](https://ziglang.org/documentation/0.17.1/#Compile-Variables)
- [std.lang.Optimize](https://ziglang.org/documentation/0.17.1/std/#std.lang.Optimize)
- [std.math.cast](https://ziglang.org/documentation/0.17.1/std/#std.math.cast)

## Done When

- `zig build test -Dmodule=06 -Dtask=09` passes.
