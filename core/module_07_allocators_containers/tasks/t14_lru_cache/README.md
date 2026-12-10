# T14: LRU Cache

## Description

Build a fixed-capacity least-recently-used cache from a hash map, heap-allocated nodes and owned key
copies.

## Requirements

- `LruCache.init(capacity: usize) LruCache` returns an empty cache that holds at most `capacity`
  entries. Callers guarantee `capacity > 0`.
- `deinit(self: *LruCache, gpa: Allocator) void` frees every entry, key and container.
- `put(self: *LruCache, gpa: Allocator, key: []const u8, value: u32) Allocator.Error!void` stores a
  cache-owned copy of `key` with `value` and makes it the most recently used entry. An existing key
  keeps its copy, gets the new `value` and does not allocate. When a new key does not fit, the least
  recently used entry is evicted and freed first.
- On `error.OutOfMemory`, `put` leaves the cache unchanged, including its entries, values and
  recency order, and leaks nothing.
- `get(self: *LruCache, key: []const u8) ?u32` returns the value of `key` and makes it the most
  recently used entry, or returns `null`.
- `peek(self: *const LruCache, key: []const u8) ?u32` returns the value of `key` without changing
  the recency order, or returns `null`.
- `remove(self: *LruCache, gpa: Allocator, key: []const u8) bool` removes and frees the entry of
  `key` and returns whether it existed.
- `count(self: *const LruCache) usize` returns the number of entries.
- `keysByRecency(self: *const LruCache, gpa: Allocator) Allocator.Error![][]const u8` returns a
  caller-owned slice of the keys from most to least recently used; the keys stay owned by the cache
  and are valid until it next changes.

## Docs

- [Lifetime and Ownership](https://ziglang.org/documentation/0.17.1/#Lifetime-and-Ownership)
- [errdefer](https://ziglang.org/documentation/0.17.1/#errdefer)
- [Optional Pointers](https://ziglang.org/documentation/0.17.1/#Optional-Pointers)
- [std.StringHashMapUnmanaged](https://ziglang.org/documentation/0.17.1/std/#std.StringHashMapUnmanaged)
- [std.HashMapUnmanaged](https://ziglang.org/documentation/0.17.1/std/#std.HashMapUnmanaged)
- [std.mem.Allocator.create](https://ziglang.org/documentation/0.17.1/std/#std.mem.Allocator.create)
- [std.mem.Allocator.destroy](https://ziglang.org/documentation/0.17.1/std/#std.mem.Allocator.destroy)
- [std.testing.checkAllAllocationFailures](https://ziglang.org/documentation/0.17.1/std/#std.testing.checkAllAllocationFailures)

## Done When

- `zig build test -Dmodule=07 -Dtask=14` passes.
