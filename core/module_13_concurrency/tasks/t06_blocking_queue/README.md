# T06: Blocking Queue

## Description

Build a bounded queue that many threads share, where producers wait while it is full and consumers wait while it is empty.

## Requirements

- `Error` is `error{Closed} || std.Io.Cancelable`.
- `BlockingQueue` has fields `buffer: []u32`, `start: usize = 0`, `len: usize = 0`, `closed: bool = false`, `mutex: std.Io.Mutex = .init`, `not_empty: std.Io.Condition = .init` and `not_full: std.Io.Condition = .init`.
- `buffer` is a ring: the oldest element is at `buffer[start]` and the queue holds `len` elements.
- `start`, `len` and `closed` are only read or written while `mutex` is held. `mutex` is taken with `lock` in `put` and `get`, and with `lockUncancelable` in `close` and `count`.
- `init(buffer: []u32) BlockingQueue` returns an open, empty queue with capacity `buffer.len`. Callers guarantee `buffer.len > 0`.
- `put(self: *BlockingQueue, io: std.Io, value: u32) Error!void` waits on `not_full` while the queue is full and open, returns `error.Closed` once it is closed, otherwise appends `value` and signals `not_empty`.
- `get(self: *BlockingQueue, io: std.Io) Error!u32` waits on `not_empty` while the queue is empty and open, removes and returns the oldest element while there is one, also after the queue is closed, and returns `error.Closed` when the queue is closed and empty. It signals `not_full` after removing an element.
- `close(self: *BlockingQueue, io: std.Io) void` marks the queue closed and wakes every waiting producer and consumer with `broadcast`. Closing twice is allowed.
- `count(self: *BlockingQueue, io: std.Io) usize` returns the number of queued elements.
- Conditions are always re-checked in a loop after `wait` returns.

## Docs

- [std.Io.Mutex](https://ziglang.org/documentation/0.17.1/std/#std.Io.Mutex)
- [std.Io.Mutex.lock](https://ziglang.org/documentation/0.17.1/std/#std.Io.Mutex.lock)
- [std.Io.Mutex.lockUncancelable](https://ziglang.org/documentation/0.17.1/std/#std.Io.Mutex.lockUncancelable)
- [std.Io.Mutex.unlock](https://ziglang.org/documentation/0.17.1/std/#std.Io.Mutex.unlock)
- [std.Io.Condition](https://ziglang.org/documentation/0.17.1/std/#std.Io.Condition)
- [std.Io.Condition.wait](https://ziglang.org/documentation/0.17.1/std/#std.Io.Condition.wait)
- [std.Io.Condition.signal](https://ziglang.org/documentation/0.17.1/std/#std.Io.Condition.signal)
- [std.Io.Condition.broadcast](https://ziglang.org/documentation/0.17.1/std/#std.Io.Condition.broadcast)
- [std.Io.Cancelable](https://ziglang.org/documentation/0.17.1/std/#std.Io.Cancelable)
- [std.testing.io](https://ziglang.org/documentation/0.17.1/std/#std.testing.io)

## Done When

- `zig build test -Dmodule=13 -Dtask=06` passes.
