# T06: ZON

## Description

Read, layer and write configuration in ZON, the Zig Object Notation used by `build.zig.zon`: import
a `.zon` file at compile time, parse ZON at runtime with diagnostics, and serialize values back.

## Requirements

- `Level`, `Output` and `Config` are given. Fields with default values may be left out of a ZON
  source; `name` is required.
- `ConfigError` is `error{ OutOfMemory, ParseZon, PrivilegedPort }`.
- `defaults() Config` returns the contents of `defaults.zon`, imported with `@import` and the result
  type `Config`.
- `parseConfig(gpa: std.mem.Allocator, arena: std.mem.Allocator, source: [:0]const u8, diagnostics: *std.zon.parse.Diagnostics) ConfigError!Config`
  parses `source` with `std.zon.parse.fromSlice`. Strings and slices of the result, and the
  diagnostics, are allocated in `arena`; `gpa` is only used for scratch memory that is freed before
  returning.
  - Invalid ZON, missing required fields, unknown fields, unknown enum tags and union fields, wrong
    types and out-of-range numbers return `error.ParseZon` and are described in `diagnostics`.
  - A `port` below `1024` returns `error.PrivilegedPort`.
- `applyOverrides(config: *Config, gpa: std.mem.Allocator, arena: std.mem.Allocator, source: [:0]const u8, diagnostics: *std.zon.parse.Diagnostics) ConfigError!void`
  updates the fields of `config.*` that `source` sets and keeps the others
  (`std.zon.parse.updateFromSlice`), with the same errors as `parseConfig`. On any error `config.*`
  is unchanged.
- `describeErrors(gpa: std.mem.Allocator, diagnostics: *const std.zon.parse.Diagnostics, path: []const u8) error{OutOfMemory}![]u8`
  returns the caller-owned text that `diagnostics` formats for `path`: one
  `<path>:<line>:<column>: error: <message>` line per error, each followed by its `note:` lines,
  separated by `\n` with no final `\n`. Without errors it returns `""`.
- `serialize(config: Config, writer: *std.Io.Writer) std.Io.Writer.Error!void` writes `config` as
  ZON in the standard formatting of `std.zon.stringify.serialize`, leaving out the fields that equal
  their default value. The output parses back to an equal `Config`.

## Docs

- [@import](https://ziglang.org/documentation/0.17.1/#import)
- [Result Types](https://ziglang.org/documentation/0.17.1/#Result-Types)
- [std.zon](https://ziglang.org/documentation/0.17.1/std/#std.zon)
- [std.zon.parse.fromSlice](https://ziglang.org/documentation/0.17.1/std/#std.zon.parse.fromSlice)
- [std.zon.parse.updateFromSlice](https://ziglang.org/documentation/0.17.1/std/#std.zon.parse.updateFromSlice)
- [std.zon.parse.Options](https://ziglang.org/documentation/0.17.1/std/#std.zon.parse.Options)
- [std.zon.parse.Diagnostics](https://ziglang.org/documentation/0.17.1/std/#std.zon.parse.Diagnostics)
- [std.zon.stringify.serialize](https://ziglang.org/documentation/0.17.1/std/#std.zon.stringify.serialize)
- [std.zon.stringify.SerializeOptions](https://ziglang.org/documentation/0.17.1/std/#std.zon.stringify.SerializeOptions)
- [std.fmt.allocPrint](https://ziglang.org/documentation/0.17.1/std/#std.fmt.allocPrint)
- [std.heap.ArenaAllocator](https://ziglang.org/documentation/0.17.1/std/#std.heap.ArenaAllocator)

## Done When

- `zig build test -Dmodule=15 -Dtask=06` passes.
