# T03: Try Propagation

## Description

Parse unsigned decimal numbers by composing fallible functions with `try`.

## Requirements

- `pub const ParseError = error{ Empty, InvalidCharacter, Overflow };`
- `parseDigit(c: u8) error{InvalidCharacter}!u4` returns the value of the decimal digit `c` (`'0'` to `'9'`), or `error.InvalidCharacter`.
- `parseU16(text: []const u8) ParseError!u16` returns the value of `text` read as unsigned decimal digits.
- `parseU16` returns `error.Empty` for an empty `text`, `error.InvalidCharacter` for any byte that is not a digit (including signs and spaces), and `error.Overflow` when the value exceeds `65535`.
- `parseU16` reads `text` left to right and returns the first error it encounters; leading zeros are allowed.
- `addDecimal(a: []const u8, b: []const u8) ParseError!u16` returns `parseU16(a) + parseU16(b)`, propagating the first error of `a`, then of `b`, and returning `error.Overflow` when the sum exceeds `65535`.
- Errors are propagated with `try`, never discarded.

## Docs

- [Errors](https://ziglang.org/documentation/0.17.1/#Errors)
- [try](https://ziglang.org/documentation/0.17.1/#try)
- [Error Set Type](https://ziglang.org/documentation/0.17.1/#Error-Set-Type)
- [Error Union Type](https://ziglang.org/documentation/0.17.1/#Error-Union-Type)
- [Type Coercion: Error Unions](https://ziglang.org/documentation/0.17.1/#Type-Coercion-Error-Unions)
- [Error Return Traces](https://ziglang.org/documentation/0.17.1/#Error-Return-Traces)
- [Builtin Overflow Functions](https://ziglang.org/documentation/0.17.1/#Builtin-Overflow-Functions)

## Done When

- `zig build test -Dmodule=03 -Dtask=03` passes.
