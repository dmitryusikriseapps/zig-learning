# T02: Format Parsing

## Description

Parse ports, colors and temperatures from text, and format durations and percentages into caller-provided buffers.

## Requirements

- `PortError = std.fmt.ParseIntError || error{ReservedPort}`.
- `parsePort(text: []const u8) PortError!u16` parses a decimal port; `0` returns `error.ReservedPort`, values above `65535` return `error.Overflow`, empty or non-digit input returns `error.InvalidCharacter`.
- `ColorError = std.fmt.ParseIntError || error{InvalidFormat}`.
- `parseHexColor(text: []const u8) ColorError!u24` parses `#RRGGBB` with upper- or lowercase hex digits; text that is not 7 bytes long or does not start with `#` returns `error.InvalidFormat`; non-hex digits return `error.InvalidCharacter`.
- `TemperatureError = std.fmt.ParseFloatError || error{MissingUnit}`.
- `parseTemperature(text: []const u8) TemperatureError!f64` parses a number followed by `C` or `F` and returns degrees Celsius (`(f - 32) * 5 / 9` for `F`); text without a trailing `C` or `F` returns `error.MissingUnit`; an invalid number returns `error.InvalidCharacter`.
- `formatDuration(buffer: []u8, seconds: u32) std.mem.PrintError![]u8` writes `<h>h <mm>m <ss>s` with minutes and seconds padded to two digits, and returns the written part of `buffer`; a too small `buffer` returns `error.NoSpaceLeft`.
- `RatioError = std.mem.PrintError || error{DivisionByZero}`.
- `formatPercent(buffer: []u8, part: u32, whole: u32) RatioError![]u8` writes `part / whole` as a percentage with one decimal digit followed by `%`; `whole == 0` returns `error.DivisionByZero`; a too small `buffer` returns `error.NoSpaceLeft`.

## Docs

- [Errors](https://ziglang.org/documentation/0.17.1/#Errors)
- [Merging Error Sets](https://ziglang.org/documentation/0.17.1/#Merging-Error-Sets)
- [std.fmt.parseInt](https://ziglang.org/documentation/0.17.1/std/#std.fmt.parseInt)
- [std.fmt.ParseIntError](https://ziglang.org/documentation/0.17.1/std/#std.fmt.ParseIntError)
- [std.fmt.parseFloat](https://ziglang.org/documentation/0.17.1/std/#std.fmt.parseFloat)
- [std.fmt.ParseFloatError](https://ziglang.org/documentation/0.17.1/std/#std.fmt.ParseFloatError)
- [std.mem.print](https://ziglang.org/documentation/0.17.1/std/#std.mem.print)
- [std.mem.PrintError](https://ziglang.org/documentation/0.17.1/std/#std.mem.PrintError)
- [std.Io.Writer.print](https://ziglang.org/documentation/0.17.1/std/#std.Io.Writer.print)

## Done When

- `zig build test -Dmodule=10 -Dtask=02` passes.
