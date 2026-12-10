# T04: Backoff and Sampling

## Description

Build algorithms on randomness and time: exponential backoff with jitter, a retry loop that sleeps
through the `Io`, reservoir sampling, and a token-bucket rate limiter whose clock is passed in.

## Requirements

- `Jitter` is `enum { none, full, equal }`.
- `Backoff` has fields `base: std.Io.Duration`, `cap: std.Io.Duration` and `jitter: Jitter = .full`.
  Callers guarantee `0 <= base <= cap <= std.math.maxInt(i64)` nanoseconds.
- `Backoff.delay(self: Backoff, r: std.Random, attempt: u32) std.Io.Duration` computes the ceiling
  `min(cap, base * 2^attempt)` exactly in nanoseconds, for every `attempt` up to
  `std.math.maxInt(u32)`, without overflow and without looping `attempt` times (a zero `base` gives
  `0`). With `.none` it returns the ceiling; with `.full` a value drawn with
  `r.uintAtMost(u64, ceiling)`; with `.equal` `ceiling / 2` (rounded down) plus a value drawn with
  `r.uintAtMost(u64, ceiling - ceiling / 2)`.
- `Flaky` has fields `failures_left: u32`, `value: u32` and `calls: u32 = 0`.
  `Flaky.call(self: *Flaky) error{Unavailable}!u32` increments `calls`; then, while
  `failures_left > 0`, it decrements `failures_left` and returns `error.Unavailable`, otherwise it
  returns `value`.
- `retry(io: std.Io, r: std.Random, backoff: Backoff, flaky: *Flaky, delays: []std.Io.Duration) (error{Unavailable} || std.Io.Cancelable)!u32`
  calls `flaky.call()` at most `delays.len + 1` times and returns the first value. Before retry
  number `k` (counting from `0`) it computes `backoff.delay(r, k)`, stores it in `delays[k]` and
  sleeps for it on the `awake` clock. After the last allowed call fails it returns that error
  without sleeping; elements of `delays` that were not needed are left unchanged.
- `Reservoir` has fields `slots: []u32` and `seen: u64 = 0`.
  `Reservoir.init(slots: []u32) Reservoir` returns an empty reservoir.
- `Reservoir.add(self: *Reservoir, r: std.Random, item: u32) void` implements Algorithm R: it
  increments `seen`; while `seen <= slots.len`, the item goes into `slots[seen - 1]` without
  drawing; otherwise it draws `j = r.uintLessThan(u64, seen)` and replaces `slots[j]` with the item
  when `j < slots.len`.
- `Reservoir.sample(self: *const Reservoir) []const u32` returns the first `min(seen, slots.len)`
  slots.
- `TokenBucket` has fields `capacity: u32`, `interval: std.Io.Duration` (the time to earn one token,
  callers guarantee it is positive), `tokens: u32` and `last: std.Io.Timestamp` (the time up to
  which tokens were credited). Time is passed in as `now`, so the bucket works with any clock and
  tests need no sleeping.
- `TokenBucket.init(capacity: u32, interval: std.Io.Duration, now: std.Io.Timestamp) TokenBucket`
  returns a full bucket with `last = now`.
- `TokenBucket.refill(self: *TokenBucket, now: std.Io.Timestamp) void` does nothing when `now` is
  not after `last`. Otherwise it credits `earned = (now - last) / interval` whole tokens: when that
  fills the bucket, `tokens` becomes `capacity` and `last` becomes `now`; otherwise `tokens` grows
  by `earned` and `last` moves forward by `earned * interval`, keeping the time toward the next
  token.
- `TokenBucket.tryTake(self: *TokenBucket, now: std.Io.Timestamp, n: u32) bool` refills, then takes
  `n` tokens and returns `true` when at least `n` are available, otherwise returns `false` and takes
  nothing.
- `TokenBucket.waitTime(self: *TokenBucket, now: std.Io.Timestamp, n: u32) ?std.Io.Duration` returns
  `null` when `n > capacity`. Otherwise it refills and returns zero when `n` tokens are available,
  or else `(n - tokens) * interval - (now - last)`. It never takes tokens.
- `TokenBucket.take(self: *TokenBucket, io: std.Io, n: u32) (error{TooMany} || std.Io.Cancelable)!void`
  reads the `awake` clock and takes `n` tokens when they are available; otherwise it sleeps for
  `waitTime` and tries again. It returns `error.TooMany` when `n > capacity`.

## Docs

- [std.Random.uintAtMost](https://ziglang.org/documentation/0.17.1/std/#std.Random.uintAtMost)
- [std.Random.uintLessThan](https://ziglang.org/documentation/0.17.1/std/#std.Random.uintLessThan)
- [std.Io.Duration](https://ziglang.org/documentation/0.17.1/std/#std.Io.Duration)
- [std.Io.Timestamp](https://ziglang.org/documentation/0.17.1/std/#std.Io.Timestamp)
- [std.Io.Timestamp.addDuration](https://ziglang.org/documentation/0.17.1/std/#std.Io.Timestamp.addDuration)
- [std.Io.Clock.now](https://ziglang.org/documentation/0.17.1/std/#std.Io.Clock.now)
- [std.Io.sleep](https://ziglang.org/documentation/0.17.1/std/#std.Io.sleep)
- [@shlWithOverflow](https://ziglang.org/documentation/0.17.1/#shlWithOverflow)
- [@divTrunc](https://ziglang.org/documentation/0.17.1/#divTrunc)
- [@min](https://ziglang.org/documentation/0.17.1/#min)
- [while with Error Unions](https://ziglang.org/documentation/0.17.1/#while-with-Error-Unions)

## Done When

- `zig build test -Dmodule=17 -Dtask=04` passes.
