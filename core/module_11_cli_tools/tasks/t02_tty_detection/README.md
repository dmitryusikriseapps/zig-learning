# T02: TTY Detection

## Description

Decide whether output gets escape codes from a `--color` choice, the environment and the kind of file being written, and draw a progress line that redraws itself only on a terminal.

## Requirements

- `ColorChoice = enum { auto, always, never }`.
- `parseColorChoice(value: []const u8) ?ColorChoice` returns the choice whose tag name equals `value`, or `null`.
- `resolveMode(io: std.Io, file: std.Io.File, choice: ColorChoice, env: *const std.process.Environ.Map) std.Io.Cancelable!std.Io.Terminal.Mode`:
  - `never` returns `.no_color` and `always` returns `.escape_codes` without inspecting `file` or `env`.
  - `auto` returns the mode detected for `file` by `std.Io.Terminal.Mode.detect`, where `NO_COLOR` and `CLICOLOR_FORCE` count as set when they exist in `env` with a non-empty value.
- `writeProgress(t: std.Io.Terminal, done: u64, total: u64) std.Io.Writer.Error!void` writes the progress `<done>/<total> (<percent>%)`:
  - `percent` is `done * 100 / total` rounded down without overflowing for any `u64` values, and `100` when `total` is `0`; a `done` greater than `total` is shown as `total`.
  - In `escape_codes` mode the progress is preceded by `\r\x1b[2K` (return to the line start and clear it) and followed by `\n` only when `done` has reached `total`.
  - In every other mode the progress is followed by `\n`.
- `writeProgress` returns `error.WriteFailed` when the terminal writer fails.

## Docs

- [enum](https://ziglang.org/documentation/0.17.1/#enum)
- [std.Io.Terminal.Mode](https://ziglang.org/documentation/0.17.1/std/#std.Io.Terminal.Mode)
- [std.Io.Terminal.Mode.detect](https://ziglang.org/documentation/0.17.1/std/#std.Io.Terminal.Mode.detect)
- [std.Io.File.isTty](https://ziglang.org/documentation/0.17.1/std/#std.Io.File.isTty)
- [std.Io.File.enableAnsiEscapeCodes](https://ziglang.org/documentation/0.17.1/std/#std.Io.File.enableAnsiEscapeCodes)
- [std.process.Environ.Map.get](https://ziglang.org/documentation/0.17.1/std/#std.process.Environ.Map.get)
- [std.meta.stringToEnum](https://ziglang.org/documentation/0.17.1/std/#std.meta.stringToEnum)
- [std.Io.Writer.print](https://ziglang.org/documentation/0.17.1/std/#std.Io.Writer.print)

## Done When

- `zig build test -Dmodule=11 -Dtask=02` passes.
