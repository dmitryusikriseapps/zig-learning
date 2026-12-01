# Module 13: Concurrency

## Read Before

- [Atomics](https://ziglang.org/documentation/0.17.1/#Atomics)
- [Thread Local Variables](https://ziglang.org/documentation/0.17.1/#Thread-Local-Variables)
- [Single Threaded Builds](https://ziglang.org/documentation/0.17.1/#Single-Threaded-Builds)
- [std.Thread](https://ziglang.org/documentation/0.17.1/std/#std.Thread)
- [std.atomic.Value](https://ziglang.org/documentation/0.17.1/std/#std.atomic.Value)
- [std.Io](https://ziglang.org/documentation/0.17.1/std/#std.Io)
- [std.Io.Future](https://ziglang.org/documentation/0.17.1/std/#std.Io.Future)
- [std.Io.Group](https://ziglang.org/documentation/0.17.1/std/#std.Io.Group)

## Reference While Coding

- [@atomicLoad](https://ziglang.org/documentation/0.17.1/#atomicLoad)
- [@atomicStore](https://ziglang.org/documentation/0.17.1/#atomicStore)
- [@atomicRmw](https://ziglang.org/documentation/0.17.1/#atomicRmw)
- [@cmpxchgStrong](https://ziglang.org/documentation/0.17.1/#cmpxchgStrong)
- [@cmpxchgWeak](https://ziglang.org/documentation/0.17.1/#cmpxchgWeak)
- [std.lang.AtomicOrder](https://ziglang.org/documentation/0.17.1/std/#std.lang.AtomicOrder)
- [std.lang.AtomicRmwOp](https://ziglang.org/documentation/0.17.1/std/#std.lang.AtomicRmwOp)
- [std.atomic.spinLoopHint](https://ziglang.org/documentation/0.17.1/std/#std.atomic.spinLoopHint)
- [std.Thread.spawn](https://ziglang.org/documentation/0.17.1/std/#std.Thread.spawn)
- [std.Thread.join](https://ziglang.org/documentation/0.17.1/std/#std.Thread.join)
- [std.Io.async](https://ziglang.org/documentation/0.17.1/std/#std.Io.async)
- [std.Io.concurrent](https://ziglang.org/documentation/0.17.1/std/#std.Io.concurrent)
- [std.Io.Cancelable](https://ziglang.org/documentation/0.17.1/std/#std.Io.Cancelable)
- [std.Io.checkCancel](https://ziglang.org/documentation/0.17.1/std/#std.Io.checkCancel)
- [std.Io.Mutex](https://ziglang.org/documentation/0.17.1/std/#std.Io.Mutex)
- [std.Io.Condition](https://ziglang.org/documentation/0.17.1/std/#std.Io.Condition)
- [std.Io.Event](https://ziglang.org/documentation/0.17.1/std/#std.Io.Event)
- [std.Io.Queue](https://ziglang.org/documentation/0.17.1/std/#std.Io.Queue)
- [std.Io.Threaded](https://ziglang.org/documentation/0.17.1/std/#std.Io.Threaded)
- [std.testing.io](https://ziglang.org/documentation/0.17.1/std/#std.testing.io)
