# T07: UTF-8 Code Points

## Description

Count, find, encode and reverse Unicode code points in UTF-8 strings.

## Requirements

- `codepointCount(text: []const u8) error{InvalidUtf8}!usize` returns the number of code points in `text`, or `error.InvalidUtf8` when `text` is not valid UTF-8.
- `firstCodepoint(text: []const u8) ?u21` returns the first code point of `text`, or `null` when `text` is empty.
- `containsCodepoint(text: []const u8, codepoint: u21) bool` returns whether `codepoint` occurs in `text`.
- `encode(codepoint: u21, out: []u8) error{ InvalidCodepoint, NoSpaceLeft }![]u8` writes the UTF-8 encoding of `codepoint` to the start of `out` and returns the written part.
- `encode` returns `error.InvalidCodepoint` for surrogates (`0xD800`–`0xDFFF`) and values above `0x10FFFF`, otherwise `error.NoSpaceLeft` when `out` is shorter than the encoding.
- `reverseCodepoints(text: []const u8, out: []u8) []u8` writes the code points of `text` in reverse order into `out`, keeping each code point's bytes in order, and returns the written part. Callers guarantee `out.len >= text.len`.
- Except for `codepointCount`, callers guarantee `text` is valid UTF-8.

## Docs

- [String Literals and Unicode Code Point Literals](https://ziglang.org/documentation/0.17.1/#String-Literals-and-Unicode-Code-Point-Literals)
- [Source Encoding](https://ziglang.org/documentation/0.17.1/#Source-Encoding)
- [Escape Sequences](https://ziglang.org/documentation/0.17.1/#Escape-Sequences)
- [std.unicode.utf8ValidateSlice](https://ziglang.org/documentation/0.17.1/std/#std.unicode.utf8ValidateSlice)
- [std.unicode.utf8CountCodepoints](https://ziglang.org/documentation/0.17.1/std/#std.unicode.utf8CountCodepoints)
- [std.unicode.Utf8View](https://ziglang.org/documentation/0.17.1/std/#std.unicode.Utf8View)
- [std.unicode.Utf8Iterator](https://ziglang.org/documentation/0.17.1/std/#std.unicode.Utf8Iterator)
- [std.unicode.utf8ByteSequenceLength](https://ziglang.org/documentation/0.17.1/std/#std.unicode.utf8ByteSequenceLength)
- [std.unicode.utf8CodepointSequenceLength](https://ziglang.org/documentation/0.17.1/std/#std.unicode.utf8CodepointSequenceLength)
- [std.unicode.utf8Encode](https://ziglang.org/documentation/0.17.1/std/#std.unicode.utf8Encode)

## Done When

- `zig build test -Dmodule=05 -Dtask=07` passes.
