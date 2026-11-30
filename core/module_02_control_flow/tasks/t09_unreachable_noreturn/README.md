# T09: Unreachable and Noreturn

## Description

Mark inputs that callers never pass as `unreachable` and stop the program through a `noreturn` function.

## Requirements

- `daysUntilWeekend(day: u3) u3` returns the number of days from `day` (`1` is Monday, `7` is Sunday) until Saturday, or `0` for Saturday and Sunday. `day == 0` is `unreachable`.
- `hexDigitValue(c: u8) u4` returns the value of the hexadecimal digit `c` (`'0'...'9'`, `'a'...'f'`, `'A'...'F'`). Every other byte is `unreachable`.
- `smallestFactor(n: u32) u32` returns the smallest divisor of `n` greater than `1`, for every `n >= 2`, without overflowing. Callers guarantee `n >= 2`.
- `halt() noreturn` panics with the message `"halt"`.
- `divide(a: u32, b: u32) u32` returns `a / b` and calls `halt` when `b` is `0`.

## Docs

- [unreachable](https://ziglang.org/documentation/0.17.1/#unreachable)
- [noreturn](https://ziglang.org/documentation/0.17.1/#noreturn)
- [Reaching Unreachable Code](https://ziglang.org/documentation/0.17.1/#Reaching-Unreachable-Code)
- [@panic](https://ziglang.org/documentation/0.17.1/#panic)
- [switch](https://ziglang.org/documentation/0.17.1/#switch)
- [while](https://ziglang.org/documentation/0.17.1/#while)

## Done When

- `zig build test -Dmodule=02 -Dtask=09` passes.
