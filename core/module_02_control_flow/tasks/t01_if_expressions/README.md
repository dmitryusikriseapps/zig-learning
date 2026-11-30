# T01: If Expressions

## Description

Pick between values with `if` expressions instead of a ternary operator.

## Requirements

- `sign(value: i32) i2` returns `-1` for negative values, `0` for zero and `1` for positive values.
- `clamp(value: i32, low: i32, high: i32) i32` returns `low` when `value < low`, `high` when `value > high`, and `value` otherwise. Callers guarantee `low <= high`.
- `max3(a: i32, b: i32, c: i32) i32` returns the largest of the three values.
- `absDiff(a: u32, b: u32) u32` returns the distance between `a` and `b` without overflowing.
- `isLeapYear(year: u32) bool` returns whether `year` is a Gregorian leap year: divisible by 4, except years divisible by 100 that are not divisible by 400.

## Docs

- [if](https://ziglang.org/documentation/0.17.1/#if)
- [Blocks](https://ziglang.org/documentation/0.17.1/#Blocks)
- [Table of Operators](https://ziglang.org/documentation/0.17.1/#Table-of-Operators)

## Done When

- `zig build test -Dmodule=02 -Dtask=01` passes.
