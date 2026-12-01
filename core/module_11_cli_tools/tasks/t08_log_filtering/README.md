# T08: Log Filtering

## Description

Filter and format log messages the way `std.log` does for the `std_options` of a program, and record them through a logger with scopes.

## Requirements

- `enabled(comptime options: std.Options, comptime level: std.log.Level, comptime scope: @EnumLiteral()) bool` returns whether a message is logged under `options`: the level of the first entry of `options.log_scope_levels` with the same scope applies, otherwise `options.log_level`; a message is logged when its level is at least as severe, with `err` the most severe and `debug` the least.
- `writeMessage(w: *std.Io.Writer, comptime level: std.log.Level, comptime scope: @EnumLiteral(), comptime format: []const u8, args: anytype) std.Io.Writer.Error!void` writes the level as text (`error`, `warning`, `info` or `debug`), then `(<scope>)` unless the scope is `.default`, then `: `, the message formatted from `format` and `args`, and `\n`.
- `Recorder(comptime options: std.Options) type` returns a logger with the fields `out: *std.Io.Writer` and `dropped: usize = 0`:
  - `log(self: *Self, comptime level: std.log.Level, comptime scope: @EnumLiteral(), comptime format: []const u8, args: anytype) std.Io.Writer.Error!void` writes the message with `writeMessage` when it is enabled under `options`, and otherwise adds `1` to `dropped`.
  - `scoped(self: *Self, comptime scope: @EnumLiteral()) Scoped(scope)` returns a value whose `err`, `warn`, `info` and `debug` methods take `format` and `args` and call `log` on `self` with that level and `scope`.
- Every function returns `error.WriteFailed` when the writer fails.

## Docs

- [Standard Library Options](https://ziglang.org/documentation/0.17.1/#Standard-Library-Options)
- [Enum Literals](https://ziglang.org/documentation/0.17.1/#Enum-Literals)
- [@EnumLiteral](https://ziglang.org/documentation/0.17.1/#EnumLiteral)
- [inline for](https://ziglang.org/documentation/0.17.1/#inline-for)
- [Generic Data Structures](https://ziglang.org/documentation/0.17.1/#Generic-Data-Structures)
- [std.Options](https://ziglang.org/documentation/0.17.1/std/#std.Options)
- [std.log](https://ziglang.org/documentation/0.17.1/std/#std.log)
- [std.log.Level](https://ziglang.org/documentation/0.17.1/std/#std.log.Level)
- [std.log.ScopeLevel](https://ziglang.org/documentation/0.17.1/std/#std.log.ScopeLevel)
- [std.log.scoped](https://ziglang.org/documentation/0.17.1/std/#std.log.scoped)
- [std.log.defaultLogFileTerminal](https://ziglang.org/documentation/0.17.1/std/#std.log.defaultLogFileTerminal)

## Done When

- `zig build test -Dmodule=11 -Dtask=08` passes.
