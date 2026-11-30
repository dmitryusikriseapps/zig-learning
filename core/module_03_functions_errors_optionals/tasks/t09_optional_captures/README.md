# T09: Optional Captures

## Description

Read bytes and digits from a text cursor kept in namespace-level variables, unwrapping optionals and error unions with captures.

## Requirements

- `pub var input: []const u8 = "";` is the text being read and `pub var position: usize = 0;` is the index of the next unread byte.
- `start(text: []const u8) void` sets `input` to `text` and `position` to `0`.
- `nextByte() ?u8` returns the next unread byte and advances `position`, or returns `null` at the end of `input`.
- `peekByte() ?u8` returns the next unread byte without advancing, or `null` at the end of `input`.
- `nextDigit() error{InvalidCharacter}!?u4` returns the value of the next unread byte when it is a decimal digit and advances; `null` at the end of `input`; `error.InvalidCharacter` without advancing when the byte is not a digit.
- `sumDigits() error{InvalidCharacter}!u32` reads every remaining digit with `nextDigit` and returns their sum, propagating `error.InvalidCharacter`.
- `countRemaining(needle: u8) usize` reads every remaining byte and returns how many equal `needle`.
- `skipSpaces() ?u8` advances past every `' '` and returns the next unread byte without consuming it, or `null` when only spaces remain.
- `nextByte`, `nextDigit` and the loops in `sumDigits` and `countRemaining` use optional and error-union captures.

## Docs

- [if with Optionals](https://ziglang.org/documentation/0.17.1/#if-with-Optionals)
- [while with Optionals](https://ziglang.org/documentation/0.17.1/#while-with-Optionals)
- [while with Error Unions](https://ziglang.org/documentation/0.17.1/#while-with-Error-Unions)
- [Optionals](https://ziglang.org/documentation/0.17.1/#Optionals)
- [try](https://ziglang.org/documentation/0.17.1/#try)
- [Namespace-Level Variables](https://ziglang.org/documentation/0.17.1/#Namespace-Level-Variables)

## Done When

- `zig build test -Dmodule=03 -Dtask=09` passes.
