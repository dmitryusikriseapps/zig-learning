# T10: Key-Value Store Wrapper

## Description

Wrap a small C key-value library in a safe Zig API that combines an opaque handle, translated status codes, zero-terminated copies, callbacks with a context and C-allocated results.

## Requirements

- `c/api.h` declares the C library and is available as `@import("c")`.
- `Store.open(max_entries: usize) error{ InvalidCapacity, OutOfMemory }!Store` returns `error.InvalidCapacity` for `0` without calling C, and `error.OutOfMemory` when `kv_open` returns `NULL`.
- `close(self: *Store) void` frees the C store.
- `put(self: *Store, gpa: Allocator, key: []const u8, value: []const u8) PutError!void` stores the entry with `kv_put`:
  - A `key` that contains a `0` byte returns `error.InvalidKey` and a `value` that contains one returns `error.InvalidValue`, both without calling C.
  - `KV_NO_MEMORY`, `KV_INVALID_KEY` and `KV_FULL` return `error.OutOfMemory`, `error.InvalidKey` and `error.Full`.
  - The zero-terminated copies C needs are allocated with `gpa` and freed before returning; a failed allocation returns `error.OutOfMemory` and leaves the store unchanged.
- `get(self: *const Store, key: [:0]const u8) ?[]const u8` returns the value of `key`, owned by the store and valid until it next changes, or `null`.
- `remove(self: *Store, key: [:0]const u8) bool` removes `key` and returns whether it existed.
- `count(self: *const Store) usize` returns the number of entries.
- `keys(self: *const Store, gpa: Allocator) Allocator.Error![][]u8` returns caller-owned copies of the keys in insertion order, collected by a callback passed to `kv_each`. After an allocation failure the callback stops the iteration, and `keys` frees everything it collected and returns `error.OutOfMemory`.
- `freeKeys(gpa: Allocator, keys: [][]u8) void` frees a result of `keys`.
- `findKey(self: *const Store, value: []const u8) ?[]const u8` returns the first key in insertion order whose value equals `value`, owned by the store and valid until it next changes, or `null`. The callback stops the iteration at the first match.
- `serialize(self: *const Store, gpa: Allocator) Allocator.Error![]u8` returns a caller-owned copy of the result of `kv_serialize` and frees the C string with `kv_free_string`. A `NULL` result returns `error.OutOfMemory`.
- No function leaks Zig or C memory, also when an allocation fails.

## Docs

- [C](https://ziglang.org/documentation/0.17.1/#C)
- [C Pointers](https://ziglang.org/documentation/0.17.1/#C-Pointers)
- [opaque](https://ziglang.org/documentation/0.17.1/#opaque)
- [Lifetime and Ownership](https://ziglang.org/documentation/0.17.1/#Lifetime-and-Ownership)
- [errdefer](https://ziglang.org/documentation/0.17.1/#errdefer)
- [Sentinel-Terminated Pointers](https://ziglang.org/documentation/0.17.1/#Sentinel-Terminated-Pointers)
- [std.mem.span](https://ziglang.org/documentation/0.17.1/std/#std.mem.span)
- [std.mem.Allocator.dupeSentinel](https://ziglang.org/documentation/0.17.1/std/#std.mem.Allocator.dupeSentinel)
- [std.mem.findScalar](https://ziglang.org/documentation/0.17.1/std/#std.mem.findScalar)
- [std.ArrayList](https://ziglang.org/documentation/0.17.1/std/#std.ArrayList)
- [std.testing.checkAllAllocationFailures](https://ziglang.org/documentation/0.17.1/std/#std.testing.checkAllAllocationFailures)

## Done When

- `zig build test -Dmodule=12 -Dtask=10` passes.
