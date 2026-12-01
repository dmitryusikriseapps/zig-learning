# T01: Spawn and Join

## Description

Split work over several OS threads that each own a disjoint part of the data, and wait for all of them before using the result.

## Requirements

- `max_threads` is `8`.
- `Error` is `error{InvalidThreadCount} || std.Thread.SpawnError`.
- `Chunk` has fields `start: usize` and `end: usize`.
- `chunk(len: usize, thread_count: usize, index: usize) Chunk` returns the range `index * len / thread_count ..< (index + 1) * len / thread_count`. Callers guarantee `thread_count > 0` and `index < thread_count`.
- `parallelSum(values: []const u64, thread_count: usize) Error!u64` spawns `thread_count` threads; thread `i` sums the values of `chunk(values.len, thread_count, i)` into its own result slot; the slots are added after every thread has been joined. Callers guarantee that the sum does not overflow.
- `parallelSquares(out: []u64, thread_count: usize) Error!void` spawns `thread_count` threads; thread `i` sets `out[j] = j * j` for every `j` in `chunk(out.len, thread_count, i)`.
- A `thread_count` of `0` or above `max_threads` returns `error.InvalidThreadCount` before spawning anything.
- Thread handles and result slots live in fixed-size arrays on the stack; nothing is heap-allocated by the caller.
- If a spawn fails, every thread that was already spawned is joined before the error is returned.
- No two threads write the same memory.

## Docs

- [defer](https://ziglang.org/documentation/0.17.1/#defer)
- [errdefer](https://ziglang.org/documentation/0.17.1/#errdefer)
- [std.Thread](https://ziglang.org/documentation/0.17.1/std/#std.Thread)
- [std.Thread.spawn](https://ziglang.org/documentation/0.17.1/std/#std.Thread.spawn)
- [std.Thread.join](https://ziglang.org/documentation/0.17.1/std/#std.Thread.join)
- [std.Thread.SpawnConfig](https://ziglang.org/documentation/0.17.1/std/#std.Thread.SpawnConfig)
- [std.Thread.SpawnError](https://ziglang.org/documentation/0.17.1/std/#std.Thread.SpawnError)

## Done When

- `zig build test -Dmodule=13 -Dtask=01` passes.
