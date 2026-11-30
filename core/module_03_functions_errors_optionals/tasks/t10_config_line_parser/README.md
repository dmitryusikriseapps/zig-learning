# T10: Config Line Parser

## Description

Parse `key = value` configuration lines into numbers and booleans, reporting every malformed line with a precise error.

## Requirements

- `pub const ConfigError = error{ MissingEquals, EmptyKey, EmptyValue, InvalidNumber, Overflow, InvalidBool };`
- The key is every byte before the first `'='` and the value is every byte after it; leading and trailing `' '` bytes of both are ignored.
- `isIgnorable(line: []const u8) bool` returns `true` when `line` is empty, contains only `' '`, or its first byte other than `' '` is `'#'`.
- `findEquals(line: []const u8) ?usize` returns the index of the first `'='` in `line`, or `null`.
- `keyMatches(line: []const u8, key: []const u8) ConfigError!bool` returns whether the key of `line` equals `key` byte for byte.
- `numberValue(line: []const u8) ConfigError!u32` returns the value of `line` read as unsigned decimal digits.
- `boolValue(line: []const u8) ConfigError!bool` returns `true` for the value `true` and `false` for the value `false`.
- `lookupNumber(line: []const u8, key: []const u8) ConfigError!?u32` returns `null` when the key of `line` is not `key` (without inspecting the value), otherwise `numberValue(line)`.
- `numberOr(line: []const u8, key: []const u8, default: u32) u32` returns `lookupNumber(line, key)`, or `default` when it returns `null` or any error.
- Errors are checked in this order and the first one is returned: `error.MissingEquals` (no `'='`), `error.EmptyKey` (key has no bytes), `error.EmptyValue` (value has no bytes), then value errors from left to right.
- `numberValue` returns `error.InvalidNumber` for a value byte that is not a digit, and `error.Overflow` as soon as the value exceeds `4294967295`.
- `boolValue` returns `error.InvalidBool` for any other non-empty value, including `TRUE` and `1`.

## Docs

- [Errors](https://ziglang.org/documentation/0.17.1/#Errors)
- [Merging Error Sets](https://ziglang.org/documentation/0.17.1/#Merging-Error-Sets)
- [try](https://ziglang.org/documentation/0.17.1/#try)
- [catch](https://ziglang.org/documentation/0.17.1/#catch)
- [Optionals](https://ziglang.org/documentation/0.17.1/#Optionals)
- [if with Optionals](https://ziglang.org/documentation/0.17.1/#if-with-Optionals)
- [Functions](https://ziglang.org/documentation/0.17.1/#Functions)
- [Builtin Overflow Functions](https://ziglang.org/documentation/0.17.1/#Builtin-Overflow-Functions)

## Done When

- `zig build test -Dmodule=03 -Dtask=10` passes.
