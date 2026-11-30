# T01: Checked Math

## Description

Perform `i32` arithmetic that reports overflow and division by zero as errors instead of invoking Illegal Behavior.

## Requirements

- `pub const MathError = error{ Overflow, DivisionByZero };`
- `checkedAdd(a: i32, b: i32) MathError!i32` returns `a + b`, or `error.Overflow` when the result does not fit in `i32`.
- `checkedSub(a: i32, b: i32) MathError!i32` returns `a - b`, or `error.Overflow`.
- `checkedMul(a: i32, b: i32) MathError!i32` returns `a * b`, or `error.Overflow`.
- `checkedDiv(a: i32, b: i32) MathError!i32` returns `a / b` rounded toward zero; `error.DivisionByZero` when `b == 0`; `error.Overflow` when `a == -2_147_483_648` and `b == -1`.
- `checkedPow(base: i32, exponent: u32) MathError!i32` returns `base` raised to `exponent` by repeated multiplication, or `error.Overflow` as soon as an intermediate product does not fit in `i32`; `checkedPow(x, 0)` is `1` for every `x`.
- No function invokes Illegal Behavior for any input.

## Docs

- [Functions](https://ziglang.org/documentation/0.17.1/#Functions)
- [Pass-by-value Parameters](https://ziglang.org/documentation/0.17.1/#Pass-by-value-Parameters)
- [Errors](https://ziglang.org/documentation/0.17.1/#Errors)
- [Error Set Type](https://ziglang.org/documentation/0.17.1/#Error-Set-Type)
- [Error Union Type](https://ziglang.org/documentation/0.17.1/#Error-Union-Type)
- [@addWithOverflow](https://ziglang.org/documentation/0.17.1/#addWithOverflow)
- [@subWithOverflow](https://ziglang.org/documentation/0.17.1/#subWithOverflow)
- [@mulWithOverflow](https://ziglang.org/documentation/0.17.1/#mulWithOverflow)
- [@divTrunc](https://ziglang.org/documentation/0.17.1/#divTrunc)

## Done When

- `zig build test -Dmodule=03 -Dtask=01` passes.
