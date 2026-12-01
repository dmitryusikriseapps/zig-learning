# T05: Thread Local

## Description

Keep per-thread counters and scratch buffers in `threadlocal` variables, and adapt to builds without threads.

## Requirements

- A namespace-level `threadlocal` variable holds a `u32` call counter, starting at `0` on every thread.
- `countCall() u32` increments the calling thread's counter and returns the new value.
- `callCount() u32` returns the calling thread's counter; `resetCalls() void` sets it to `0`.
- `countOnThreads(calls: []const u32, results: []u32) RunError!void` runs one job per element of `calls`: job `i` calls `countCall` `calls[i]` times on a fresh counter and stores the final `callCount()` in `results[i]`. `RunError` is `error{TooManyJobs} || std.Thread.SpawnError`. More than `8` jobs returns `error.TooManyJobs` before running anything. Callers guarantee `results.len == calls.len`.
- When threads are available, every job runs on its own spawned thread and all threads are joined before `countOnThreads` returns, also when a spawn fails.
- When `@import("builtin").single_threaded` is `true`, `std.Thread.spawn` is never referenced: every job runs on the calling thread, and the calling thread's counter is the same afterwards as before.
- In both cases the calling thread's counter is unchanged by `countOnThreads`.
- `formatScratch(value: u64) []const u8` writes `value` in decimal into a namespace-level `threadlocal` buffer of 20 bytes and returns the written part. The slice stays valid until the next call on the same thread; calls on other threads never change it.
- `workerCount(requested: usize) usize` returns `1` in single-threaded builds, otherwise `requested`, but at least `1`.

## Docs

- [Thread Local Variables](https://ziglang.org/documentation/0.17.1/#Thread-Local-Variables)
- [Namespace Level Variables](https://ziglang.org/documentation/0.17.1/#Namespace-Level-Variables)
- [Single Threaded Builds](https://ziglang.org/documentation/0.17.1/#Single-Threaded-Builds)
- [Compile Variables](https://ziglang.org/documentation/0.17.1/#Compile-Variables)
- [std.Thread.spawn](https://ziglang.org/documentation/0.17.1/std/#std.Thread.spawn)
- [std.fmt.bufPrint](https://ziglang.org/documentation/0.17.1/std/#std.fmt.bufPrint)

## Done When

- `zig build test -Dmodule=13 -Dtask=05` passes.
