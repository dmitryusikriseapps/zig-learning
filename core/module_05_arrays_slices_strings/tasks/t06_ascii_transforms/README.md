# T06: ASCII Transforms

## Description

Change the case of ASCII text in place or into caller buffers, trim it and validate identifiers.

## Requirements

- `toUpperInto(text: []const u8, out: []u8) []u8` writes `text` with ASCII letters uppercased into `out` and returns the written part of `out`. Callers guarantee `out.len >= text.len`.
- `lowerInPlace(text: []u8) void` lowercases every ASCII letter of `text` in place.
- `capitalizeWords(text: []const u8, out: []u8) []u8` writes `text` into `out` with the first byte of every word uppercased and every other letter lowercased, and returns the written part of `out`. A word is a run of bytes that are not ASCII whitespace. Callers guarantee `out.len >= text.len`.
- `trimWhitespace(text: []const u8) []const u8` returns `text` without leading and trailing ASCII whitespace.
- `equalIgnoreCase(a: []const u8, b: []const u8) bool` returns whether `a` and `b` are equal when ASCII case is ignored.
- `isIdentifier(text: []const u8) bool` returns whether `text` is non-empty, starts with an ASCII letter or `_`, and contains only ASCII letters, digits and `_`.
- Bytes that are not ASCII letters are copied unchanged.

## Docs

- [Slices](https://ziglang.org/documentation/0.17.1/#Slices)
- [std.ascii.upperString](https://ziglang.org/documentation/0.17.1/std/#std.ascii.upperString)
- [std.ascii.toUpper](https://ziglang.org/documentation/0.17.1/std/#std.ascii.toUpper)
- [std.ascii.toLower](https://ziglang.org/documentation/0.17.1/std/#std.ascii.toLower)
- [std.ascii.isWhitespace](https://ziglang.org/documentation/0.17.1/std/#std.ascii.isWhitespace)
- [std.ascii.whitespace](https://ziglang.org/documentation/0.17.1/std/#std.ascii.whitespace)
- [std.ascii.isAlphabetic](https://ziglang.org/documentation/0.17.1/std/#std.ascii.isAlphabetic)
- [std.ascii.isAlphanumeric](https://ziglang.org/documentation/0.17.1/std/#std.ascii.isAlphanumeric)
- [std.ascii.eqlIgnoreCase](https://ziglang.org/documentation/0.17.1/std/#std.ascii.eqlIgnoreCase)
- [std.mem.trim](https://ziglang.org/documentation/0.17.1/std/#std.mem.trim)

## Done When

- `zig build test -Dmodule=05 -Dtask=06` passes.
