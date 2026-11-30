# T02: Optional Lookup

## Description

Search byte strings and integer lists, returning `null` when nothing is found.

## Requirements

- `indexOf(haystack: []const u8, needle: u8) ?usize` returns the index of the first `needle` in `haystack`, or `null`.
- `lastIndexOf(haystack: []const u8, needle: u8) ?usize` returns the index of the last `needle` in `haystack`, or `null`.
- `maxValue(values: []const i32) ?i32` returns the largest element, or `null` when `values` is empty.
- `indexOrEnd(haystack: []const u8, needle: u8) usize` returns `indexOf(haystack, needle)`, or `haystack.len` when `needle` is absent.
- `indexOfPresent(haystack: []const u8, needle: u8) usize` returns `indexOf(haystack, needle)`. Callers guarantee `needle` is present.
- `cappedMax(values: []const i32, cap: ?i32) ?i32` returns `maxValue(values)`, limited to at most `cap` when `cap` is not `null`; `null` when `values` is empty.

## Docs

- [Optionals](https://ziglang.org/documentation/0.17.1/#Optionals)
- [Optional Type](https://ziglang.org/documentation/0.17.1/#Optional-Type)
- [null](https://ziglang.org/documentation/0.17.1/#null)
- [if with Optionals](https://ziglang.org/documentation/0.17.1/#if-with-Optionals)
- [Type Coercion: Optionals](https://ziglang.org/documentation/0.17.1/#Type-Coercion-Optionals)
- [Attempt to Unwrap Null](https://ziglang.org/documentation/0.17.1/#Attempt-to-Unwrap-Null)

## Done When

- `zig build test -Dmodule=03 -Dtask=02` passes.
