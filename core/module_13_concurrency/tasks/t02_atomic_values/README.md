# T02: Atomic Values

## Description

Collect statistics and claim slots from many threads at once through `std.atomic.Value` fields instead of locks.

## Requirements

- `Snapshot` has fields `count: u64`, `total: u64`, `min: ?u64` and `max: ?u64`.
- `Stats` has fields `count`, `total`, `min` and `max`, each a `std.atomic.Value(u64)`, initialized to `0`, `0`, `std.math.maxInt(u64)` and `0`.
- `record(self: *Stats, sample: u64) void` increments `count`, adds `sample` to `total`, and lowers `min` and raises `max` to include `sample`, each with one atomic read-modify-write call and `.monotonic` ordering. Callers guarantee that `total` does not overflow.
- `snapshot(self: *const Stats) Snapshot` loads every field; `min` and `max` are `null` when `count` is `0`.
- `reset(self: *Stats) Snapshot` swaps every field back to its initial value and returns the values it replaced, with `null` for `min` and `max` when the replaced `count` was `0`.
- `recordParallel(stats: *Stats, samples: []const u64, thread_count: usize) RecordError!void` spawns `thread_count` threads; thread `i` records `samples[j]` for every `j` with `j % thread_count == i`; all threads are joined before it returns, also when a spawn fails. `RecordError` is `error{InvalidThreadCount} || std.Thread.SpawnError`; a `thread_count` of `0` or above `8` returns `error.InvalidThreadCount`.
- `ClaimSet` has field `bits: std.atomic.Value(u64)`, initialized to `0`.
- `claim(self: *ClaimSet, index: u6) bool` sets bit `index` with one atomic call and returns `true` only for the call that changed it from `0` to `1`.
- `isClaimed(self: *const ClaimSet, index: u6) bool` returns whether bit `index` is set.

## Docs

- [Atomics](https://ziglang.org/documentation/0.17.1/#Atomics)
- [std.atomic.Value](https://ziglang.org/documentation/0.17.1/std/#std.atomic.Value)
- [std.atomic.Value.fetchAdd](https://ziglang.org/documentation/0.17.1/std/#std.atomic.Value.fetchAdd)
- [std.atomic.Value.fetchMin](https://ziglang.org/documentation/0.17.1/std/#std.atomic.Value.fetchMin)
- [std.atomic.Value.fetchMax](https://ziglang.org/documentation/0.17.1/std/#std.atomic.Value.fetchMax)
- [std.atomic.Value.swap](https://ziglang.org/documentation/0.17.1/std/#std.atomic.Value.swap)
- [std.atomic.Value.bitSet](https://ziglang.org/documentation/0.17.1/std/#std.atomic.Value.bitSet)
- [std.lang.AtomicOrder](https://ziglang.org/documentation/0.17.1/std/#std.lang.AtomicOrder)
- [std.Thread.spawn](https://ziglang.org/documentation/0.17.1/std/#std.Thread.spawn)

## Done When

- `zig build test -Dmodule=13 -Dtask=02` passes.
