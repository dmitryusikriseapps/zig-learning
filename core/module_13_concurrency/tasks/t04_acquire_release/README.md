# T04: Acquire and Release

## Description

Hand data from one thread to another without locks by publishing it with a release store and reading it after an acquire load.

## Requirements

- `Mailbox` has fields `message: [4]u64 = undefined` and `ready: std.atomic.Value(bool) = .init(false)`.
- `publish(self: *Mailbox, message: [4]u64) void` writes `message` with a plain assignment and then stores `true` in `ready` with `.release`. Callers guarantee that it is called at most once.
- `tryTake(self: *const Mailbox) ?[4]u64` loads `ready` with `.acquire` and returns a copy of `message` when it is `true`, otherwise `null`.
- `SpscQueue` is a bounded FIFO queue for exactly one producer thread and one consumer thread. It has fields `buffer: []u64`, `head: std.atomic.Value(usize) = .init(0)` and `tail: std.atomic.Value(usize) = .init(0)`.
- `head` counts pops and is only stored by the consumer; `tail` counts pushes and is only stored by the producer; both wrap around with `+%`. The element of counter `n` lives in `buffer[n % buffer.len]`.
- `init(buffer: []u64) SpscQueue` returns an empty queue with capacity `buffer.len`. Callers guarantee `buffer.len > 0`.
- `tryPush(self: *SpscQueue, value: u64) bool` returns `false` when `tail -% head` equals the capacity; otherwise it writes `value` with a plain assignment, stores `tail +% 1` with `.release` and returns `true`. It loads `head` with `.acquire` and its own `tail` with `.monotonic`.
- `tryPop(self: *SpscQueue) ?u64` returns `null` when `head` equals `tail`; otherwise it reads the oldest element with a plain read, stores `head +% 1` with `.release` and returns the element. It loads `tail` with `.acquire` and its own `head` with `.monotonic`.
- `len(self: *const SpscQueue) usize` returns `tail -% head`, loading both with `.acquire`.

## Docs

- [Atomics](https://ziglang.org/documentation/0.17.1/#Atomics)
- [Wrapping Operations](https://ziglang.org/documentation/0.17.1/#Wrapping-Operations)
- [std.atomic.Value](https://ziglang.org/documentation/0.17.1/std/#std.atomic.Value)
- [std.atomic.Value.load](https://ziglang.org/documentation/0.17.1/std/#std.atomic.Value.load)
- [std.atomic.Value.store](https://ziglang.org/documentation/0.17.1/std/#std.atomic.Value.store)
- [std.lang.AtomicOrder](https://ziglang.org/documentation/0.17.1/std/#std.lang.AtomicOrder)

## Done When

- `zig build test -Dmodule=13 -Dtask=04` passes.
