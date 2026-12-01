# T07: Async and Await

## Description

Start functions with `io.async` and `io.concurrent`, collect their results through futures, and see which work needs real concurrency.

## Requirements

- `max_chunks` is `16`.
- `sum(values: []const u64) u64` returns the sum of `values`. Callers guarantee that it does not overflow.
- `sumBoth(io: std.Io, a: []const u64, b: []const u64) u64` starts `sum(a)` with `io.async`, computes `sum(b)` on the calling task, then awaits the future and returns both sums added.
- `sumChunks(io: std.Io, chunks: []const []const u64) error{TooManyChunks}!u64` starts one `io.async` call of `sum` per chunk, keeping the futures in a fixed-size array, then awaits every future in order and returns the total. More than `max_chunks` chunks returns `error.TooManyChunks` before starting anything.
- `handOff(io: std.Io, count: u32) HandOffError!u64` creates a `std.Io.Queue(u32)` with a one-element buffer, starts a producer with `io.concurrent` that puts `1`, `2`, …, `count` into the queue and then closes it, takes values from the queue on the calling task until it reports `error.Closed`, awaits the producer, and returns the sum of the taken values. `HandOffError` is `std.Io.ConcurrentError || std.Io.Cancelable`.
- The producer returns `std.Io.Cancelable!void`, closes the queue on every exit path, and treats `error.Closed` from `putOne` as the end of its work.
- Once the producer is started, `handOff` awaits it before returning a sum, and cancels it with `Future.cancel` when taking a value fails.
- With an `Io` that cannot run tasks concurrently, `sumBoth` and `sumChunks` still return the right result, and `handOff` returns `error.ConcurrencyUnavailable`.

## Docs

- [std.Io.async](https://ziglang.org/documentation/0.17.1/std/#std.Io.async)
- [std.Io.concurrent](https://ziglang.org/documentation/0.17.1/std/#std.Io.concurrent)
- [std.Io.Future](https://ziglang.org/documentation/0.17.1/std/#std.Io.Future)
- [std.Io.Future.await](https://ziglang.org/documentation/0.17.1/std/#std.Io.Future.await)
- [std.Io.Future.cancel](https://ziglang.org/documentation/0.17.1/std/#std.Io.Future.cancel)
- [std.Io.ConcurrentError](https://ziglang.org/documentation/0.17.1/std/#std.Io.ConcurrentError)
- [std.Io.Queue](https://ziglang.org/documentation/0.17.1/std/#std.Io.Queue)
- [std.Io.QueueClosedError](https://ziglang.org/documentation/0.17.1/std/#std.Io.QueueClosedError)
- [std.Io.Threaded](https://ziglang.org/documentation/0.17.1/std/#std.Io.Threaded)
- [std.Io.Threaded.init_single_threaded](https://ziglang.org/documentation/0.17.1/std/#std.Io.Threaded.init_single_threaded)
- [errdefer](https://ziglang.org/documentation/0.17.1/#errdefer)

## Done When

- `zig build test -Dmodule=13 -Dtask=07` passes.
