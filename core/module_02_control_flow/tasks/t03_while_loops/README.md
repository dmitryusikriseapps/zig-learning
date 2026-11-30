# T03: While Loops

## Description

Repeat digit and number-theory computations with `while` loops and continue expressions.

## Requirements

- `digitSum(value: u64) u32` returns the sum of the decimal digits of `value`.
- `gcd(a: u64, b: u64) u64` returns the greatest common divisor of `a` and `b`; `gcd(x, 0)` and `gcd(0, x)` are `x`, and `gcd(0, 0)` is `0`.
- `collatzSteps(start: u64) u32` returns the number of Collatz steps (`n / 2` for even `n`, `3 * n + 1` for odd `n`) needed to reach `1`. Callers guarantee `start >= 1` and that no intermediate value overflows `u64`.
- `reverseDigits(value: u32) u64` returns `value` with its decimal digits reversed; trailing zeros of `value` are dropped.

## Docs

- [while](https://ziglang.org/documentation/0.17.1/#while)
- [Labeled while](https://ziglang.org/documentation/0.17.1/#Labeled-while)
- [Table of Operators](https://ziglang.org/documentation/0.17.1/#Table-of-Operators)

## Done When

- `zig build test -Dmodule=02 -Dtask=03` passes.
