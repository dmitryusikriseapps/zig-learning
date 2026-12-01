# T09: Cancelation

## Description

Stop running tasks with `Future.cancel` and `Group.cancel`, clean up when `error.Canceled` arrives, and add cancelation points to CPU-bound loops.

## Requirements

- `waitForSignal(io: std.Io, signal: *std.Io.Event, value: u32, canceled: *std.atomic.Value(u32)) std.Io.Cancelable!u32` waits on `signal` and returns `value` once it is set. When the wait returns `error.Canceled`, it increments `canceled` with an `errdefer` and returns the error.
- `CancelReport` has fields `result: std.Io.Cancelable!u32` and `cleanups: u32`.
- `cancelWaiter(io: std.Io) std.Io.ConcurrentError!CancelReport` starts `waitForSignal` with `io.concurrent` on an event that is never set, cancels the future and returns its result together with the final value of the `canceled` counter.
- `finish(io: std.Io, done: *std.Io.Event, value: u32) std.Io.Cancelable!u32` sets `done` and returns `value`.
- `cancelFinished(io: std.Io, value: u32) (std.Io.ConcurrentError || std.Io.Cancelable)!u32` starts `finish` with `io.concurrent`, waits until `done` is set, then cancels the future and returns its result. When waiting fails, the future is canceled before the error is returned.
- `crunch(io: std.Io, limit: u64, progress: *std.atomic.Value(u64)) std.Io.Cancelable!u64` adds every `i` in `0..<limit` with `+%` and returns the total. Before adding an `i` with `i % 1024 == 0` it calls `io.checkCancel`. After adding `i` it stores `i + 1` in `progress` with `.monotonic`.
- `cancelGroup(io: std.Io, worker_count: u32) std.Io.ConcurrentError!u32` starts `worker_count` `waitForSignal` workers with `Group.concurrent` on one event that is never set, cancels the group, and returns how many workers incremented the `canceled` counter. When starting a worker fails, the group is canceled before the error is returned.

## Docs

- [errdefer](https://ziglang.org/documentation/0.17.1/#errdefer)
- [Wrapping Operations](https://ziglang.org/documentation/0.17.1/#Wrapping-Operations)
- [std.Io.Cancelable](https://ziglang.org/documentation/0.17.1/std/#std.Io.Cancelable)
- [std.Io.Future.cancel](https://ziglang.org/documentation/0.17.1/std/#std.Io.Future.cancel)
- [std.Io.Group.cancel](https://ziglang.org/documentation/0.17.1/std/#std.Io.Group.cancel)
- [std.Io.checkCancel](https://ziglang.org/documentation/0.17.1/std/#std.Io.checkCancel)
- [std.Io.concurrent](https://ziglang.org/documentation/0.17.1/std/#std.Io.concurrent)
- [std.Io.Event](https://ziglang.org/documentation/0.17.1/std/#std.Io.Event)

## Done When

- `zig build test -Dmodule=13 -Dtask=09` passes.
