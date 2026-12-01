# T08: Generational Handles

## Description

Address values by small generational handles instead of pointers, so stale references are detected instead of reading freed or reused memory.

## Requirements

- `Handle` is `packed struct(u16)` with the fields `index: u10` and `generation: u6`.
- `max_slots` is `1024`, the number of indices a `u10` can hold.
- `Pool(comptime T: type) type` returns a struct with these fields, so `.{}` is an empty pool:
  - `slots: std.MultiArrayList(Slot) = .empty`, where `Slot` is the public struct `{ value: T, generation: u6, alive: bool }`.
  - `free: std.ArrayList(u10) = .empty`, the indices of dead slots.
  - `live: usize = 0`.
- `Error` is `std.mem.Allocator.Error || error{PoolFull}`.
- `deinit(self: *Self, gpa: std.mem.Allocator) void` frees all memory.
- `insert(self: *Self, gpa: std.mem.Allocator, value: T) Error!Handle` stores `value` and returns its handle:
  - If there are dead slots, it reuses the most recently freed one with that slot's current generation. It asserts with `std.debug.assert` that the reused slot is dead.
  - Otherwise it appends a new slot with generation `0`.
  - It returns `error.PoolFull` when all `max_slots` slots are alive.
  - On any error the pool is unchanged.
- `contains(self: *const Self, handle: Handle) bool` returns whether the slot at `handle.index` exists, is alive, and has generation `handle.generation`. A handle that fails this check is stale.
- `get(self: *const Self, handle: Handle) ?*T` returns a pointer to the stored value, or `null` for a stale handle. The pointer is valid until the next `insert`.
- `remove(self: *Self, handle: Handle) ?T` marks the slot dead, adds `1` to its generation (wrapping from `63` to `0`), records the index as free, and returns the value. A stale handle returns `null` and changes nothing. `remove` never allocates and cannot fail, so `insert` must reserve space in `free` for every slot it appends.
- The stale-handle branches of `get` and `remove` are marked with `@branchHint(.unlikely)`.
- `count(self: *const Self) usize` returns the number of live values.
- `handles(self: *const Self, out: []Handle) []Handle` writes the handles of all live values in slot order into `out` and returns the filled part. Callers guarantee `out` is large enough.
- After 64 remove-and-reuse cycles of one slot, its generation is back where it started, so an old handle for that slot becomes valid again.

## Docs

- [std.MultiArrayList](https://ziglang.org/documentation/0.17.1/std/#std.MultiArrayList)
- [std.ArrayList](https://ziglang.org/documentation/0.17.1/std/#std.ArrayList)
- [std.debug.assert](https://ziglang.org/documentation/0.17.1/std/#std.debug.assert)
- [@branchHint](https://ziglang.org/documentation/0.17.1/#branchHint)
- [packed struct](https://ziglang.org/documentation/0.17.1/#packed-struct)
- [Wrapping Operations](https://ziglang.org/documentation/0.17.1/#Wrapping-Operations)
- [Generic Data Structures](https://ziglang.org/documentation/0.17.1/#Generic-Data-Structures)

## Done When

- `zig build test -Dmodule=14 -Dtask=08` passes.
