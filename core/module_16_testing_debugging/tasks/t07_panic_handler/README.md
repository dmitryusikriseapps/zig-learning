# T07: Panic Handler

## Description

Give a program its own panic handler, trigger each kind of safety check on purpose, and see how
panics, errors returned from `main` and `@trap` end the process.

## Requirements

This task has no `solution.zig`. Complete `project/src/main.zig`; `main` and `find` are given. Build
and run the program from `project/` with `zig build run -- <scenario> [number]`, e.g.
`zig build run -- index 5`, or with `-Doptimize=ReleaseSafe`.

- The root source file declares `pub const panic = std.debug.FullPanic(handlePanic);`. This
  namespace replaces the default panic handler for `@panic`, `std.debug.panic` and every safety
  check, which pass `handlePanic` the message and the address of the code that panicked.
- `handlePanic(msg: []const u8, first_trace_addr: ?usize) noreturn` writes `crash: <msg>\n` to
  stderr. When `show_trace` is set (the environment variable `CRASH_TRACE` exists), it then writes
  the current stack trace with `std.debug.dumpCurrentStackTrace`, starting at `first_trace_addr` (or
  its own return address when that is `null`), so that the first frame is the function that
  panicked, not the handler. Finally it exits with code `70`.
- Each scenario function computes its result with the operation that has the matching safety check,
  never with an explicit check or `@panic`:
  - `overflow(n: u8) u8` returns `n + 1`: `overflow 255` panics with `integer overflow`;
  - `index(i: usize) u8` returns element `i` of the array `.{ 10, 20, 30 }`: `index 5` panics with
    `index out of bounds: index 5, len 3`;
  - `unwrapNull(value: ?u8) u8` unwraps `value` with `.?`: `null 0` panics with
    `attempt to use null value`;
  - `cast(n: u32) u8` converts with `@intCast`: `cast 300` panics with
    `integer does not fit in destination type`;
  - `even(n: u32) u32` returns `n` and marks odd `n` as `unreachable`: `unreachable 3` panics with
    `reached unreachable code`;
  - `unwrapError(n: u32) u32` returns `find(n)` with `catch unreachable`: `unwrap 0` panics with
    `attempt to unwrap error: NotFound`.
- The task tests build the program with `zig build -Doptimize=<mode> --prefix <dir>` and run it:
  - in Debug and ReleaseSafe builds, every scenario above prints its result on stdout and exits with
    `0` for valid input, and prints exactly `crash: <message>\n` on stderr and exits with `70` for
    the inputs shown; `panic 3` prints `crash: gave up after 3 attempts\n`;
  - with `CRASH_TRACE=1`, `overflow 255` prints the message and then a stack trace whose first frame
    is `overflow` and which includes `main`;
  - `fail` returns `error.Failed` from `main`, which does not panic: the program prints
    `error: Failed` and exits with `1`;
  - `trap` executes `@trap()`, which does not call any handler: the process is killed by a signal
    (`std.process.Child.Term.signal`).
- `@breakpoint()` is the related builtin for debugging: it stops the program in an attached
  debugger, and like `@trap` it ends the process with a signal when no debugger is attached. The
  task doesn't use it.

## Docs

- [Panic Handler](https://ziglang.org/documentation/0.17.1/#Panic-Handler)
- [Special Root Declarations](https://ziglang.org/documentation/0.17.1/#Special-Root-Declarations)
- [@panic](https://ziglang.org/documentation/0.17.1/#panic)
- [@trap](https://ziglang.org/documentation/0.17.1/#trap)
- [@breakpoint](https://ziglang.org/documentation/0.17.1/#breakpoint)
- [Illegal Behavior](https://ziglang.org/documentation/0.17.1/#Illegal-Behavior)
- [Optimization Mode](https://ziglang.org/documentation/0.17.1/#Optimization-Mode)
- [std.debug.FullPanic](https://ziglang.org/documentation/0.17.1/std/#std.debug.FullPanic)
- [std.debug.defaultPanic](https://ziglang.org/documentation/0.17.1/std/#std.debug.defaultPanic)
- [std.debug.dumpCurrentStackTrace](https://ziglang.org/documentation/0.17.1/std/#std.debug.dumpCurrentStackTrace)
- [std.debug.StackUnwindOptions](https://ziglang.org/documentation/0.17.1/std/#std.debug.StackUnwindOptions)
- [std.debug.print](https://ziglang.org/documentation/0.17.1/std/#std.debug.print)
- [std.process.exit](https://ziglang.org/documentation/0.17.1/std/#std.process.exit)
- [std.process.Child.Term](https://ziglang.org/documentation/0.17.1/std/#std.process.Child.Term)

## Done When

- `zig build test -Dmodule=16 -Dtask=07` passes.
