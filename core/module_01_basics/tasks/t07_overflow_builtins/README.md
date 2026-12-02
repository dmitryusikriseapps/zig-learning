# T07: Overflow Builtins

## Description

Detect integer overflow explicitly and use the carry bit to add 128-bit numbers made of 64-bit halves.

## Requirements

- `addOverflows(a: u32, b: u32) bool` returns whether `a + b` overflows `u32`.
- `mulOverflows(a: i32, b: i32) bool` returns whether `a * b` overflows `i32`.
- `shlOverflows(value: u8, amount: u3) bool` returns whether `value << amount` shifts out a `1` bit.
- `carryOut(a: u64, b: u64, carry_in: u1) u1` returns the carry out of `a + b + carry_in`.
- `add128(a_high: u64, a_low: u64, b_high: u64, b_low: u64) u128` returns the sum of the two 128-bit numbers
  `a_high:a_low` and `b_high:b_low`, wrapping modulo 2^128.
- No function invokes integer-overflow Illegal Behavior for any input.

## Docs

- [Builtin Overflow Functions](https://ziglang.org/documentation/0.17.1/#Builtin-Overflow-Functions)
- [@addWithOverflow](https://ziglang.org/documentation/0.17.1/#addWithOverflow)
- [@mulWithOverflow](https://ziglang.org/documentation/0.17.1/#mulWithOverflow)
- [@shlWithOverflow](https://ziglang.org/documentation/0.17.1/#shlWithOverflow)
- [@as](https://ziglang.org/documentation/0.17.1/#as)
- [Wrapping Operations](https://ziglang.org/documentation/0.17.1/#Wrapping-Operations)

## Done When

- `zig build test -Dmodule=01 -Dtask=07` passes.
