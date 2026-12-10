# T05: Source Locations

## Description

Use `@src()` to report where a check failed and to trace which functions run, with their nesting.

## Requirements

- `@src()` returns a `std.lang.SourceLocation` (`module`, `file`, `fn_name`, `line`, `column`) for
  the place where it is written. A helper that wants its caller's location takes a `SourceLocation`
  parameter, and the caller passes `@src()`.
- `formatLocation(src: std.lang.SourceLocation, out: *std.Io.Writer) std.Io.Writer.Error!void`
  writes `<file>:<line>:<column> in <fn_name>`, e.g. `src/parser.zig:42:9 in parseNumber`, without a
  line break.
- `tag(comptime src: std.lang.SourceLocation) []const u8` returns `<file>:<line>`, e.g.
  `src/parser.zig:42`, built at compile time without a buffer.
- `check(ok: bool, src: std.lang.SourceLocation, out: *std.Io.Writer) error{ CheckFailed, WriteFailed }!void`
  does nothing when `ok` is `true`. Otherwise it writes `check failed at <location>\n`, with the
  location as `formatLocation` writes it, and returns `error.CheckFailed`.
- `Tracer` (fields and types given) records up to `capacity` events, each with its kind, the
  location it was given and a depth; `len` is the number of events and `depth` the number of open
  entries.
- `Tracer.enter(self: *Tracer, src: std.lang.SourceLocation) error{TraceFull}!void` records an
  `.enter` event at the current depth, then increases the depth.
- `Tracer.exit(self: *Tracer, src: std.lang.SourceLocation) error{ TraceFull, UnbalancedExit }!void`
  returns `error.UnbalancedExit` when no entry is open, or when the innermost open entry, the most
  recent `.enter` at depth `depth - 1`, has a different `fn_name` or `file` than `src`. Otherwise it
  decreases the depth and records an `.exit` event at the new depth. Any call, `enter` or `exit`,
  that would record a `capacity + 1`-th event returns `error.TraceFull`. A failing call changes
  nothing.
- `Tracer.dump(self: *const Tracer, out: *std.Io.Writer) std.Io.Writer.Error!void` writes one line
  per event: two spaces per depth level, then `> ` for `.enter` or `< ` for `.exit`, the function
  name and `(<file>:<line>)`, e.g. `  > inner (solution_test.zig:87)`.

## Docs

- [@src](https://ziglang.org/documentation/0.17.1/#src)
- [Compile-Time Parameters](https://ziglang.org/documentation/0.17.1/#Compile-Time-Parameters)
- [defer](https://ziglang.org/documentation/0.17.1/#defer)
- [std.lang.SourceLocation](https://ziglang.org/documentation/0.17.1/std/#std.lang.SourceLocation)
- [std.fmt.comptimePrint](https://ziglang.org/documentation/0.17.1/std/#std.fmt.comptimePrint)
- [std.Io.Writer.splatByteAll](https://ziglang.org/documentation/0.17.1/std/#std.Io.Writer.splatByteAll)
- [std.mem.eql](https://ziglang.org/documentation/0.17.1/std/#std.mem.eql)

## Done When

- `zig build test -Dmodule=16 -Dtask=05` passes.
