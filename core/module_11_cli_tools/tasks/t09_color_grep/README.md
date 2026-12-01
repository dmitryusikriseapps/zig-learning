# T09: Color Grep

## Description

Stream lines from a reader, select the ones that contain a pattern, and write them to a terminal with highlighted matches and colored line numbers.

## Requirements

- `Options = struct { ignore_case: bool = false, line_numbers: bool = false, invert: bool = false, max_count: ?usize = null }`.
- `GrepError = std.Io.Terminal.SetColorError || error{ ReadFailed, StreamTooLong, EmptyPattern }`.
- `grep(r: *std.Io.Reader, t: std.Io.Terminal, pattern: []const u8, options: Options) GrepError!usize` writes the selected lines of `r` to `t` and returns their number:
  - Lines are separated by `\n`; a final line without `\n` is still a line; empty input has no lines.
  - A line is selected when it contains `pattern`, or when it does not contain it with `invert`; with `ignore_case`, ASCII letters match regardless of case.
  - Each selected line is written followed by `\n`. With `line_numbers` it is preceded by its 1-based number in `green` followed by `reset` and `:`.
  - Without `invert`, every non-overlapping occurrence of `pattern`, searched from left to right, is written between `bold` plus `red` and `reset`; the original bytes of the line are kept.
  - With `max_count`, reading stops right after that many lines have been selected; `0` selects nothing and reads nothing.
  - Returns `error.EmptyPattern` for an empty `pattern` before reading.
  - Returns `error.StreamTooLong` when a line does not fit in the buffer of `r`, `error.ReadFailed` when `r` fails and `error.WriteFailed` when the terminal writer fails.
- Only one line is held at a time; nothing is allocated, and the writer is not flushed.

## Docs

- [while with Optionals](https://ziglang.org/documentation/0.17.1/#while-with-Optionals)
- [Default Field Values](https://ziglang.org/documentation/0.17.1/#Default-Field-Values)
- [std.Io.Reader.takeDelimiter](https://ziglang.org/documentation/0.17.1/std/#std.Io.Reader.takeDelimiter)
- [std.Io.Terminal.setColor](https://ziglang.org/documentation/0.17.1/std/#std.Io.Terminal.setColor)
- [std.mem.find](https://ziglang.org/documentation/0.17.1/std/#std.mem.find)
- [std.mem.findPos](https://ziglang.org/documentation/0.17.1/std/#std.mem.findPos)
- [std.ascii.findIgnoreCasePos](https://ziglang.org/documentation/0.17.1/std/#std.ascii.findIgnoreCasePos)
- [std.testing.Reader](https://ziglang.org/documentation/0.17.1/std/#std.testing.Reader)

## Done When

- `zig build test -Dmodule=11 -Dtask=09` passes.
