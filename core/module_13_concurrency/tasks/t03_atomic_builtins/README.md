# T03: Atomic Builtins

## Description

Build an id generator, a spin lock and a capped counter on plain fields that are only ever accessed through the atomic builtins.

## Requirements

- Every field below is a plain value, not a `std.atomic.Value`, and every access to it after initialization uses `@atomicLoad`, `@atomicStore`, `@atomicRmw`, `@cmpxchgStrong` or `@cmpxchgWeak`.
- `IdGenerator` has field `next: u32 = 1`; `take(self: *IdGenerator) u32` returns `next` and increments it with one `@atomicRmw`, so concurrent callers never get the same id.
- `SpinLock` has field `locked: bool = false`.
- `tryLock(self: *SpinLock) bool` changes `locked` from `false` to `true` with `@cmpxchgStrong` using `.acquire` on success and returns whether it did.
- `lock(self: *SpinLock) void` retries `@cmpxchgWeak` with `.acquire` on success until it changes `locked` from `false` to `true`, calling `std.atomic.spinLoopHint` between attempts.
- `unlock(self: *SpinLock) void` stores `false` with `.release`. Callers guarantee that the lock is held.
- `isLocked(self: *const SpinLock) bool` loads `locked` with `.monotonic`.
- `addCapped(value: *u32, amount: u32, cap: u32) bool` atomically replaces `value.*` with `value.* + amount` and returns `true` when that sum does not overflow and is at most `cap`; otherwise it leaves `value.*` unchanged and returns `false`. It loads the current value with `@atomicLoad` and retries `@cmpxchgWeak` from the value it returns until the exchange succeeds or the sum is rejected.

## Docs

- [Atomics](https://ziglang.org/documentation/0.17.1/#Atomics)
- [@atomicLoad](https://ziglang.org/documentation/0.17.1/#atomicLoad)
- [@atomicStore](https://ziglang.org/documentation/0.17.1/#atomicStore)
- [@atomicRmw](https://ziglang.org/documentation/0.17.1/#atomicRmw)
- [@cmpxchgStrong](https://ziglang.org/documentation/0.17.1/#cmpxchgStrong)
- [@cmpxchgWeak](https://ziglang.org/documentation/0.17.1/#cmpxchgWeak)
- [@addWithOverflow](https://ziglang.org/documentation/0.17.1/#addWithOverflow)
- [std.lang.AtomicOrder](https://ziglang.org/documentation/0.17.1/std/#std.lang.AtomicOrder)
- [std.lang.AtomicRmwOp](https://ziglang.org/documentation/0.17.1/std/#std.lang.AtomicRmwOp)
- [std.atomic.spinLoopHint](https://ziglang.org/documentation/0.17.1/std/#std.atomic.spinLoopHint)

## Done When

- `zig build test -Dmodule=13 -Dtask=03` passes.
