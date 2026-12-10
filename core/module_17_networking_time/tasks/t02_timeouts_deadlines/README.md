# T02: Timeouts and Deadlines

## Description

Bound waits with `std.Io.Timeout`, share one deadline across several waits, race work against a
timer with `std.Io.Select` and cancel the loser, and retry until a deadline.

## Requirements

- `waitAll(io: std.Io, events: []std.Io.Event, timeout: std.Io.Timeout) std.Io.Event.WaitTimeoutError!void`
  waits on each event in order with `Event.waitTimeout`. It turns `timeout` into a deadline once,
  before the first wait, so that all waits together end by that deadline; `.none` waits without a
  limit. It returns `error.Timeout` from the first wait that times out. Events that are already set
  never wait, even when the deadline has passed.
- `WithTimeoutError` is `error{Timeout} || std.Io.ConcurrentError || std.Io.Cancelable`.
- `withTimeout(io: std.Io, comptime work: fn (std.Io, u32) std.Io.Cancelable!u32, input: u32, timeout: std.Io.Duration) WithTimeoutError!u32`
  races `work(io, input)` against `io.sleep(timeout, .awake)` in one `std.Io.Select` with a
  two-element buffer. It starts the work first and then the timer, both with `Select.concurrent`,
  and awaits the first result: the work's result is returned as is, the timer returns
  `error.Timeout`.
- Before `withTimeout` returns, on every path, the task that did not finish is canceled with
  `Select.cancelDiscard`, so that a failed start of the timer also cancels the started work.
- `Flaky` has fields `failures_left: u32`, `value: u32` and `calls: u32 = 0`.
- `Flaky.call(self: *Flaky) error{Unavailable}!u32` increments `calls`; then, while
  `failures_left > 0`, it decrements `failures_left` and returns `error.Unavailable`, otherwise it
  returns `value`.
- `retryUntil(io: std.Io, flaky: *Flaky, interval: std.Io.Duration, timeout: std.Io.Duration) (error{Timeout} || std.Io.Cancelable)!u32`
  computes a deadline `timeout` from now on the `awake` clock once, then calls `flaky.call()` until
  it returns a value. After a failed call it returns `error.Timeout` when the deadline has been
  reached, otherwise it sleeps for `interval` or for the time left until the deadline, whichever is
  shorter, and calls again. So the last call happens at the deadline, never later.
- Cancelation of the calling task returns `error.Canceled` from every function.

## Docs

- [std.Io.Timeout](https://ziglang.org/documentation/0.17.1/std/#std.Io.Timeout)
- [std.Io.Timeout.toDeadline](https://ziglang.org/documentation/0.17.1/std/#std.Io.Timeout.toDeadline)
- [std.Io.Clock.Duration](https://ziglang.org/documentation/0.17.1/std/#std.Io.Clock.Duration)
- [std.Io.Clock.Timestamp](https://ziglang.org/documentation/0.17.1/std/#std.Io.Clock.Timestamp)
- [std.Io.Clock.Timestamp.fromNow](https://ziglang.org/documentation/0.17.1/std/#std.Io.Clock.Timestamp.fromNow)
- [std.Io.Clock.Timestamp.durationFromNow](https://ziglang.org/documentation/0.17.1/std/#std.Io.Clock.Timestamp.durationFromNow)
- [std.Io.Event.waitTimeout](https://ziglang.org/documentation/0.17.1/std/#std.Io.Event.waitTimeout)
- [std.Io.Select](https://ziglang.org/documentation/0.17.1/std/#std.Io.Select)
- [std.Io.sleep](https://ziglang.org/documentation/0.17.1/std/#std.Io.sleep)
- [std.Io.ConcurrentError](https://ziglang.org/documentation/0.17.1/std/#std.Io.ConcurrentError)
- [Compile-Time Parameters](https://ziglang.org/documentation/0.17.1/#Compile-Time-Parameters)
- [Tagged union](https://ziglang.org/documentation/0.17.1/#Tagged-union)

## Done When

- `zig build test -Dmodule=17 -Dtask=02` passes.
