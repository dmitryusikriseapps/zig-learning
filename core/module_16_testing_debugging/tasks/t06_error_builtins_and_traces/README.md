# T06: Error Builtins and Traces

## Description

Convert between errors, their names and their integer codes, narrow `anyerror` to a smaller error
set safely, and inspect error return traces.

## Requirements

- Every error name has one integer code (`@intFromError`, a `u16` by default) in the whole program,
  whichever error set it appears in. Codes are not stable between builds, so compare them only with
  codes from the same build.
- `describe(err: anyerror, out: *std.Io.Writer) std.Io.Writer.Error!void` writes
  `error.<name> (code <n>)`, e.g. `error.NotFound (code 145)`, using `@errorName` and
  `@intFromError`.
- `narrow(comptime E: type, err: anyerror) ?E` returns `err` as a value of type `E` when the error
  set `E` contains it, and `null` otherwise. It converts with `@errorCast` only after checking the
  members of `E` (`@typeInfo(E).error_set`), since `@errorCast` of a non-member is illegal behavior.
  Callers guarantee that `E` is an error set other than `anyerror`.
- `fromCode(comptime E: type, code: u16) ?E` returns the member of `E` whose code is `code`, and
  `null` for every other code, including `0` and codes no error has. It calls `@errorFromInt` only
  with codes it found in `E`, since `@errorFromInt` of an unused code is illegal behavior.
- In builds with error return tracing (Debug by default), `@errorReturnTrace()` returns a pointer to
  the `std.lang.StackTrace` of the current call chain: every function that returns an error, through
  `try`, `return err` or `return error.X`, adds one entry to its `index`, which keeps counting after
  `instruction_addresses` is full. Handling the error with `catch` or `else |err|` restores `index`
  at the end of the handler unless the handler returns an error. In other builds
  `@errorReturnTrace()` returns `null`.
- `traceDepth(func: *const fn () anyerror!void) ?usize` calls `func` once and returns how many
  entries the trace gained by the time `func` returned its error, e.g. `3` when `func` tries a
  function that tries a function that returns `error.Boom`. It returns `null` when `func` succeeds
  or when traces are disabled. Entries that were in the trace before the call don't count.
- `writeTrace(func: *const fn () anyerror!void, out: *std.Io.Writer) std.Io.Writer.Error!bool` calls
  `func` once; when it fails and traces are enabled, writes the trace with
  `std.debug.writeErrorReturnTrace` without color escape codes and returns `true`. Otherwise it
  writes nothing and returns `false`. The trace lists one source location per entry, innermost
  first, e.g. `.../solution_test.zig:62:5: 0x... in failDeep (...)`.
- The task tests that need traces skip themselves with `error.SkipZigTest` when
  `@errorReturnTrace()` is `null`, e.g. with `-Doptimize=ReleaseSafe`.

## Docs

- [Errors](https://ziglang.org/documentation/0.17.1/#Errors)
- [The Global Error Set](https://ziglang.org/documentation/0.17.1/#The-Global-Error-Set)
- [Error Return Traces](https://ziglang.org/documentation/0.17.1/#Error-Return-Traces)
- [Implementation Details](https://ziglang.org/documentation/0.17.1/#Implementation-Details)
- [@errorName](https://ziglang.org/documentation/0.17.1/#errorName)
- [@intFromError](https://ziglang.org/documentation/0.17.1/#intFromError)
- [@errorFromInt](https://ziglang.org/documentation/0.17.1/#errorFromInt)
- [@errorCast](https://ziglang.org/documentation/0.17.1/#errorCast)
- [@errorReturnTrace](https://ziglang.org/documentation/0.17.1/#errorReturnTrace)
- [Invalid Error Code](https://ziglang.org/documentation/0.17.1/#Invalid-Error-Code)
- [Invalid Error Set Cast](https://ziglang.org/documentation/0.17.1/#Invalid-Error-Set-Cast)
- [std.lang.StackTrace](https://ziglang.org/documentation/0.17.1/std/#std.lang.StackTrace)
- [std.lang.Type.ErrorSet](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.ErrorSet)
- [std.debug.writeErrorReturnTrace](https://ziglang.org/documentation/0.17.1/std/#std.debug.writeErrorReturnTrace)
- [std.Io.Terminal](https://ziglang.org/documentation/0.17.1/std/#std.Io.Terminal)

## Done When

- `zig build test -Dmodule=16 -Dtask=06` passes.
