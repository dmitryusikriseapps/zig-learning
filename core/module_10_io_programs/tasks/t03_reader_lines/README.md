# T03: Reader Lines

## Description

Read newline-separated text from any `std.Io.Reader` to count lines, sum numbers and search for text.

## Requirements

- `LineError = error{ ReadFailed, StreamTooLong }`.
- Lines are separated by `\n`; a final line without `\n` is still a line; empty input has no lines.
- `countLines(r: *std.Io.Reader) LineError!usize` returns the number of lines, including empty ones.
- `SumError = LineError || std.fmt.ParseIntError`.
- `sumNumbers(r: *std.Io.Reader) SumError!i64` returns the sum of one decimal `i64` per line; spaces, tabs and `\r` around a number are ignored; blank lines are skipped; a line that is not a number returns `error.InvalidCharacter`; a number or sum outside `i64` returns `error.Overflow`.
- `findLine(r: *std.Io.Reader, needle: []const u8) LineError!?usize` returns the 1-based number of the first line containing `needle`, or `null` when no line contains it.
- Every function returns `error.ReadFailed` when `r` fails and `error.StreamTooLong` when a line does not fit in the buffer of `r`.

## Docs

- [Optionals](https://ziglang.org/documentation/0.17.1/#Optionals)
- [while with Optionals](https://ziglang.org/documentation/0.17.1/#while-with-Optionals)
- [std.Io.Reader](https://ziglang.org/documentation/0.17.1/std/#std.Io.Reader)
- [std.Io.Reader.takeDelimiter](https://ziglang.org/documentation/0.17.1/std/#std.Io.Reader.takeDelimiter)
- [std.Io.Reader.fixed](https://ziglang.org/documentation/0.17.1/std/#std.Io.Reader.fixed)
- [std.mem.trim](https://ziglang.org/documentation/0.17.1/std/#std.mem.trim)
- [std.mem.find](https://ziglang.org/documentation/0.17.1/std/#std.mem.find)
- [std.fmt.parseInt](https://ziglang.org/documentation/0.17.1/std/#std.fmt.parseInt)
- [std.math.add](https://ziglang.org/documentation/0.17.1/std/#std.math.add)

## Done When

- `zig build test -Dmodule=10 -Dtask=03` passes.
