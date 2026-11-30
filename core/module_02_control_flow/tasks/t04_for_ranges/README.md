# T04: For Ranges

## Description

Sum and count over integer ranges with `for` loops.

## Requirements

- `sumRange(start: u32, end: u32) u64` returns the sum of every integer in `start..end` (end excluded), or `0` when `start >= end`.
- `countMultiples(limit: u32, divisor: u32) u32` returns how many integers in `1...limit` are divisible by `divisor`. Callers guarantee `divisor != 0`.
- `factorial(n: u5) u64` returns `n!`, with `0! == 1`. Callers guarantee `n <= 20`.
- `sumOfSquares(n: u32) u64` returns `1*1 + 2*2 + ... + n*n`, or `0` when `n` is `0`. Callers guarantee the result fits in `u64`.

## Docs

- [for](https://ziglang.org/documentation/0.17.1/#for)
- [Integers](https://ziglang.org/documentation/0.17.1/#Integers)
- [@as](https://ziglang.org/documentation/0.17.1/#as)

## Done When

- `zig build test -Dmodule=02 -Dtask=04` passes.
