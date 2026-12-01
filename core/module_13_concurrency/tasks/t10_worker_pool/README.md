# T10: Worker Pool

## Description

Feed inputs through a bounded queue to a group of concurrent workers that parse them, count results in atomics, and stop early after too many failures.

## Requirements

- `Options` has fields `worker_count: usize`, `queue_capacity: usize` and `max_failures: u64`.
- `Report` has fields `processed: u64`, `failed: u64` and `sum: u64`.
- `RunError` is `error{ InvalidOptions, TooManyFailures } || std.mem.Allocator.Error || std.Io.ConcurrentError || std.Io.Cancelable`.
- `run(io: std.Io, gpa: std.mem.Allocator, inputs: []const []const u8, options: Options) RunError!Report` processes every input and returns a `Report`.
- Any option equal to `0` returns `error.InvalidOptions` before anything is allocated or started.
- `run` allocates a buffer of `queue_capacity` input indices with `gpa` for a `std.Io.Queue(usize)` and frees it before returning, on every path.
- `run` starts `worker_count` workers with `Group.concurrent` on one `std.Io.Group`, then puts the index of every input into the queue in order, closes the queue and awaits the group.
- A worker takes indices until the queue reports `error.Closed`. It parses `inputs[index]` as a decimal `u32`; on success it adds the value to `sum` and increments `processed`, otherwise it increments `failed`. The three counters are `std.atomic.Value(u64)` values shared by all workers.
- The worker whose failure makes `failed` reach `max_failures` closes the queue, so that `run` stops putting indices when `putOne` reports `error.Closed`.
- After the group finishes, `run` returns `error.TooManyFailures` when `failed` is at least `max_failures`, otherwise a `Report` with the counter values.
- When starting a worker or putting an index fails with any other error, `run` closes the queue, cancels the group and returns the error; no worker keeps running after `run` returns.

## Docs

- [std.Io.Group](https://ziglang.org/documentation/0.17.1/std/#std.Io.Group)
- [std.Io.Group.concurrent](https://ziglang.org/documentation/0.17.1/std/#std.Io.Group.concurrent)
- [std.Io.Group.await](https://ziglang.org/documentation/0.17.1/std/#std.Io.Group.await)
- [std.Io.Group.cancel](https://ziglang.org/documentation/0.17.1/std/#std.Io.Group.cancel)
- [std.Io.Queue](https://ziglang.org/documentation/0.17.1/std/#std.Io.Queue)
- [std.Io.ConcurrentError](https://ziglang.org/documentation/0.17.1/std/#std.Io.ConcurrentError)
- [std.Io.Cancelable](https://ziglang.org/documentation/0.17.1/std/#std.Io.Cancelable)
- [std.atomic.Value](https://ziglang.org/documentation/0.17.1/std/#std.atomic.Value)
- [std.fmt.parseInt](https://ziglang.org/documentation/0.17.1/std/#std.fmt.parseInt)
- [errdefer](https://ziglang.org/documentation/0.17.1/#errdefer)

## Done When

- `zig build test -Dmodule=13 -Dtask=10` passes.
