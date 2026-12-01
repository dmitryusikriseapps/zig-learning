# T01: Terminal Colors

## Description

Write status tags, diff lines and log levels in color through a `std.Io.Terminal`, and strip escape codes from colored text.

## Requirements

- Colors are set only through `std.Io.Terminal.setColor`, so a terminal in `no_color` mode produces plain text.
- `levelColor(level: std.log.Level) std.Io.Terminal.Color` returns `red` for `err`, `yellow` for `warn`, `green` for `info` and `bright_black` for `debug`.
- `writeStatus(t: std.Io.Terminal, passed: bool, message: []const u8) std.Io.Terminal.SetColorError!void` writes `[`, the tag, `] `, `message` and `\n`; the tag is `PASS` when `passed` and `FAIL` otherwise; before the tag it sets `bold`, then `green` for `PASS` or `red` for `FAIL`, and after the tag it sets `reset`.
- `writeDiffLine(t: std.Io.Terminal, line: []const u8) std.Io.Terminal.SetColorError!void` writes `line` followed by `\n`:
  - A line starting with `+++ ` or `--- ` is wrapped in `bold` and `reset`.
  - Any other line starting with `+` is wrapped in `green` and `reset`, with `-` in `red` and `reset`, with `@@` in `cyan` and `reset`.
  - Every other line, including the empty line, is written without setting a color.
  - `reset` is set before the `\n`.
- `StripError = error{NoSpaceLeft}`.
- `stripEscapes(input: []const u8, buffer: []u8) StripError![]u8` copies `input` into `buffer` without escape sequences and returns the written part of `buffer`:
  - An escape sequence is `\x1b[` followed by bytes up to and including the first byte in the range `@`...`~`.
  - An unterminated escape sequence at the end of `input` is removed.
  - An `\x1b` byte that is not followed by `[` is copied.
  - Returns `error.NoSpaceLeft` when the result does not fit in `buffer`.
- Every function returns `error.WriteFailed` when the terminal writer fails.

## Docs

- [Tagged union](https://ziglang.org/documentation/0.17.1/#Tagged-union)
- [switch](https://ziglang.org/documentation/0.17.1/#switch)
- [std.Io.Terminal](https://ziglang.org/documentation/0.17.1/std/#std.Io.Terminal)
- [std.Io.Terminal.Color](https://ziglang.org/documentation/0.17.1/std/#std.Io.Terminal.Color)
- [std.Io.Terminal.Mode](https://ziglang.org/documentation/0.17.1/std/#std.Io.Terminal.Mode)
- [std.Io.Terminal.setColor](https://ziglang.org/documentation/0.17.1/std/#std.Io.Terminal.setColor)
- [std.log.Level](https://ziglang.org/documentation/0.17.1/std/#std.log.Level)
- [std.mem.startsWith](https://ziglang.org/documentation/0.17.1/std/#std.mem.startsWith)

## Done When

- `zig build test -Dmodule=11 -Dtask=01` passes.
