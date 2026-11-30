# T09: Multiline Literals and Escapes

## Description

Return a multiline help text, count lines, and convert between raw bytes and escaped text.

## Requirements

- `usage() []const u8` returns exactly these five lines joined by `'\n'`, with no trailing newline:
  - `Usage: tool [options] <file>`
  - (an empty line)
  - `Options:`
  - `  -h, --help     Print this help`
  - `  -v, --verbose  Print more output`
- `lineCount(text: []const u8) usize` returns the number of lines in `text`; lines are separated by `'\n'`, a trailing `'\n'` does not start a new line, and empty text has `0` lines.
- `escape(text: []const u8, out: []u8) error{NoSpaceLeft}![]u8` writes `text` into `out` with the bytes `'\n'`, `'\r'`, `'\t'`, `'\\'` and `'"'` replaced by the strings `"\\n"`, `"\\r"`, `"\\t"`, `"\\\\"` and `"\\\""`, every other byte below `0x20` or at least `0x7F` replaced by `"\\x"` followed by two lowercase hex digits, and all other bytes copied; it returns the written part of `out`.
- `escape` returns `error.NoSpaceLeft` when the escaped text does not fit in `out`.
- `unescape(text: []const u8, out: []u8) error{InvalidEscape}![]u8` reverses `escape`, accepting upper- and lowercase hex digits, and returns the written part of `out`. Callers guarantee `out.len >= text.len`.
- `unescape` returns `error.InvalidEscape` for a `'\\'` followed by any byte other than `'n'`, `'r'`, `'t'`, `'\\'`, `'"'` and `'x'`, a `'\\'` at the end of `text`, or a `"\\x"` not followed by two hex digits.

## Docs

- [Multiline String Literals](https://ziglang.org/documentation/0.17.1/#Multiline-String-Literals)
- [Escape Sequences](https://ziglang.org/documentation/0.17.1/#Escape-Sequences)
- [String Literals and Unicode Code Point Literals](https://ziglang.org/documentation/0.17.1/#String-Literals-and-Unicode-Code-Point-Literals)
- [switch](https://ziglang.org/documentation/0.17.1/#switch)
- [std.mem.countScalar](https://ziglang.org/documentation/0.17.1/std/#std.mem.countScalar)

## Done When

- `zig build test -Dmodule=05 -Dtask=09` passes.
