# T06: Saturating Arithmetic

## Description

Clamp volume, audio and balance calculations to the limits of their integer types.

## Requirements

- `raiseVolume(level: u7, delta: u7) u7` returns `level + delta`, clamped to `127`.
- `lowerVolume(level: u7, delta: u7) u7` returns `level - delta`, clamped to `0`.
- `amplify(sample: i16, gain: i16) i16` returns `sample * gain`, clamped to the `i16` range.
- `shiftLeftSaturating(value: u16, amount: u4) u16` returns `value` shifted left by `amount` bits, clamped to `65535`.
- `withdraw(balance: i32, amount: i32) i32` returns `balance - amount`, clamped to the `i32` range.
- No function invokes integer-overflow Illegal Behavior for any input.

## Docs

- [Table of Operators](https://ziglang.org/documentation/0.17.1/#Table-of-Operators)
- [Integers](https://ziglang.org/documentation/0.17.1/#Integers)
- [Integer Overflow](https://ziglang.org/documentation/0.17.1/#Integer-Overflow)

## Done When

- `zig build test -Dmodule=01 -Dtask=06` passes.
