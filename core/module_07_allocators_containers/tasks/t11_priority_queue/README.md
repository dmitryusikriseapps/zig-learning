# T11: Priority Queue

## Description

Schedule jobs, select the largest or closest values and merge sorted slices with the binary heap
`std.PriorityQueue`.

## Requirements

- `std.PriorityQueue(T, Context, compareFn)` is unmanaged: it starts as `.empty` (or
  `.initContext(context)` when `Context` is not `void`), receives the allocator in `push` and
  `deinit`, and `pop` removes the item that `compareFn(context, a, b)` orders first (`.lt` means `a`
  comes out before `b`). Its comparators are passed by name like the sort comparators of T10.
- `compareJobs(context: void, a: Job, b: Job) std.math.Order` returns `.lt` when `a` runs before
  `b`, `.gt` when `b` runs first, and `.eq` for equal `priority` and `seq`. The higher `priority`
  runs first; on equal priorities the smaller `seq` (the earlier submission) runs first.
- `Scheduler` has the fields `queue: std.PriorityQueue(Job, void, compareJobs) = .empty` and
  `next_seq: u64 = 0`, and `deinit(self: *Scheduler, gpa: Allocator) void` frees the queue.
- `submit(self: *Scheduler, gpa: Allocator, name: []const u8, priority: u8) Allocator.Error!void`
  adds a job named `name` (borrowed, not copied) with `priority` and the next submission number. On
  `error.OutOfMemory`, the scheduler's jobs are unchanged.
- `next(self: *Scheduler) ?[]const u8` removes the job that runs first and returns its name, or
  returns `null` when there are no jobs. `peek(self: *const Scheduler) ?[]const u8` returns the same
  name without removing the job. `count(self: *const Scheduler) usize` returns the number of waiting
  jobs.
- `topK(gpa: Allocator, values: []const i64, k: usize) Allocator.Error![]i64` returns a caller-owned
  slice of the `k` largest values of `values` (all of them when there are fewer), largest first;
  equal values appear as often as they occur. It keeps at most `k + 1` values in a min-heap,
  replacing the smallest kept value when a larger one comes, so its memory use does not grow with
  `values.len`.
- `nearest(gpa: Allocator, values: []const i32, target: i32, k: usize) Allocator.Error![]i32`
  returns a caller-owned slice of the `k` values of `values` (all of them when there are fewer)
  closest to `target`, closest first, and the smaller value first on equal distance. Its queue uses
  `target` as the comparator context. Distances do not overflow for any `i32` values.
- `mergeSorted(gpa: Allocator, lists: []const []const i32) Allocator.Error![]i32` returns a
  caller-owned ascending slice of all values of `lists`, each of which is ascending. Its queue holds
  at most one entry per list: the next value of that list and where it came from.
- `topK`, `nearest` and `mergeSorted` return `error.OutOfMemory` when an allocation fails and leak
  nothing.

## Docs

- [std.PriorityQueue](https://ziglang.org/documentation/0.17.1/std/#std.PriorityQueue)
- [std.math.Order](https://ziglang.org/documentation/0.17.1/std/#std.math.Order)
- [std.math.order](https://ziglang.org/documentation/0.17.1/std/#std.math.order)
- [@abs](https://ziglang.org/documentation/0.17.1/#abs)
- [errdefer](https://ziglang.org/documentation/0.17.1/#errdefer)
- [std.testing.checkAllAllocationFailures](https://ziglang.org/documentation/0.17.1/std/#std.testing.checkAllAllocationFailures)

## Done When

- `zig build test -Dmodule=07 -Dtask=11` passes.
