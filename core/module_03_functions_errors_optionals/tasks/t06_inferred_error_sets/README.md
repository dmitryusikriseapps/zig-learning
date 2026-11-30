# T06: Inferred Error Sets

## Description

Validate passwords with functions whose error sets are inferred by the compiler.

## Requirements

- Every function returning an error union uses an inferred error set (`!T`).
- `checkLength(password: []const u8) !void` returns `error.TooShort` when `password` has fewer than 8 bytes and `error.TooLong` when it has more than 64 bytes.
- `checkHasDigit(password: []const u8) !void` returns `error.MissingDigit` when `password` contains no byte in `'0'..'9'`.
- `checkHasUppercase(password: []const u8) !void` returns `error.MissingUppercase` when `password` contains no byte in `'A'..'Z'`.
- `checkNoSpaces(password: []const u8) !void` returns `error.ContainsSpace` when `password` contains `' '`.
- `validatePassword(password: []const u8) !void` runs `checkLength`, `checkHasDigit`, `checkHasUppercase` and `checkNoSpaces` in this order and returns the first error.
- `countFailures(password: []const u8) u3` returns how many of the four checks fail.

## Docs

- [Inferred Error Sets](https://ziglang.org/documentation/0.17.1/#Inferred-Error-Sets)
- [Errors](https://ziglang.org/documentation/0.17.1/#Errors)
- [try](https://ziglang.org/documentation/0.17.1/#try)
- [catch](https://ziglang.org/documentation/0.17.1/#catch)
- [if](https://ziglang.org/documentation/0.17.1/#if)
- [for](https://ziglang.org/documentation/0.17.1/#for)

## Done When

- `zig build test -Dmodule=03 -Dtask=06` passes.
