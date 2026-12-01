# T08: Groups and Events

## Description

Run many tasks as one `Io.Group`, collect their results and errors through per-task slots, and hold tasks at a start gate made of an `Io.Event`.

## Requirements

- `Job` has fields `text: []const u8`, `value: ?u32 = null` and `err: ?std.fmt.ParseIntError = null`.
- `parseJob(job: *Job) void` parses `text` as a decimal `u32` into `value`, or stores the parse error in `err`.
- `parseAll(io: std.Io, jobs: []Job) ParseAllError!u64` starts one `parseJob` per job with `Group.async` on a single `std.Io.Group`, awaits the group, and then returns the sum of all values, or the `err` of the failed job with the lowest index. `ParseAllError` is `std.Io.Cancelable || std.fmt.ParseIntError`.
- `GateResult` has fields `before: u32` and `after: u32`.
- `openGate(io: std.Io, worker_count: u32) GateError!GateResult` creates an unset `std.Io.Event` gate and a `std.atomic.Value(u32)` counter, and starts `worker_count` workers with `Group.concurrent`. Each worker waits on the gate and then increments the counter. After starting every worker, `openGate` reads the counter into `before`, sets the gate, awaits the group and reads the counter into `after`. `GateError` is `std.Io.ConcurrentError || std.Io.Cancelable`.
- When starting a worker fails, `openGate` cancels the group, so that every waiting worker returns `error.Canceled` from the gate, and returns the error.

## Docs

- [std.Io.Group](https://ziglang.org/documentation/0.17.1/std/#std.Io.Group)
- [std.Io.Group.async](https://ziglang.org/documentation/0.17.1/std/#std.Io.Group.async)
- [std.Io.Group.concurrent](https://ziglang.org/documentation/0.17.1/std/#std.Io.Group.concurrent)
- [std.Io.Group.await](https://ziglang.org/documentation/0.17.1/std/#std.Io.Group.await)
- [std.Io.Group.cancel](https://ziglang.org/documentation/0.17.1/std/#std.Io.Group.cancel)
- [std.Io.Event](https://ziglang.org/documentation/0.17.1/std/#std.Io.Event)
- [std.Io.Event.wait](https://ziglang.org/documentation/0.17.1/std/#std.Io.Event.wait)
- [std.Io.Event.set](https://ziglang.org/documentation/0.17.1/std/#std.Io.Event.set)
- [std.atomic.Value](https://ziglang.org/documentation/0.17.1/std/#std.atomic.Value)
- [std.fmt.parseInt](https://ziglang.org/documentation/0.17.1/std/#std.fmt.parseInt)
- [std.fmt.ParseIntError](https://ziglang.org/documentation/0.17.1/std/#std.fmt.ParseIntError)

## Done When

- `zig build test -Dmodule=13 -Dtask=08` passes.
