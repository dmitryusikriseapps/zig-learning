# T10: Zero-Bit Types

## Description

Use zero-bit types (`void`, `u0`, `[0]T`, structs whose fields are all zero-bit) to turn hash maps
into sets and a generic container into a counter, and measure what they cost.

## Requirements

- A type is zero-bit when `@sizeOf` it is `0`: `void`, `u0`, `[0]T`, arrays of zero-bit elements,
  and structs whose fields are all zero-bit, such as `struct {}`. It has a single value (`{}` for
  `void`, `0` for `u0`, `.{}` for `[0]T` and `struct {}`), so storing it takes no memory and no
  code.
- `firstRepeat(gpa: std.mem.Allocator, items: []const u32) std.mem.Allocator.Error!?u32` returns the
  first item of `items` that equals an earlier item, or `null` when all items are distinct:
  - It keeps the items seen so far in a `std.AutoHashMapUnmanaged(u32, void)` used as a set.
  - It frees all memory before returning, and returns `error.OutOfMemory` when an allocation fails.
- `dedupe(gpa: std.mem.Allocator, items: []const u32) std.mem.Allocator.Error![]u32` returns the
  distinct items of `items` in the order of their first occurrence, in a new slice the caller owns:
  - It collects them in a `std.array_hash_map.Auto(u32, void)`, which keeps keys in insertion order.
  - It frees all temporary memory, and on `error.OutOfMemory` it leaks nothing.
- `soaBytes(comptime T: type, n: usize) usize` returns the number of bytes `std.MultiArrayList(T)`
  needs to store `n` elements of the struct `T`: the sum of `@sizeOf` of every field type, times
  `n`. Each field is a separate column, so there is no padding between fields, and zero-bit fields
  add nothing.
- `Groups(comptime K: type, comptime V: type)` returns a struct with the field
  `map: std.array_hash_map.Auto(K, std.ArrayList(V)) = .empty`, so `.{}` is empty. It maps each key
  to the list of values added under it, with keys in the order they were first added. All methods
  that take `gpa` use the same allocator.
  - `deinit(self, gpa: std.mem.Allocator) void` frees every value list and the map.
  - `add(self, gpa: std.mem.Allocator, key: K, value: V) std.mem.Allocator.Error!void` appends
    `value` to the list of `key`. A new key gets a new list and goes after all existing keys. On
    `error.OutOfMemory` the groups are unchanged: a new key is not added.
  - `count(self, key: K) usize` returns the number of values added under `key`, or `0` for a key
    without a group.
  - `values(self, key: K) []const V` returns the values of `key` in the order they were added, or an
    empty slice.
  - `keys(self) []const K` returns the keys in the order they were first added.
  - `total(self) usize` returns the number of values in all groups.
  - `remove(self, gpa: std.mem.Allocator, key: K) bool` removes the group of `key`, frees its list
    and returns `true`. The other keys keep their order. A key without a group returns `false`.
- `Groups` has no special cases for zero-bit types. With a zero-bit `V`, it is an ordered set
  (`keys`) with a counter per key (`count`), and `add` for a key that already has a group never
  allocates, because a `std.ArrayList` of a zero-bit type needs no memory. With a zero-bit `K`, such
  as `void`, there is at most one group.

## Docs

- [Zero Bit Types](https://ziglang.org/documentation/0.17.1/#Zero-Bit-Types)
- [void](https://ziglang.org/documentation/0.17.1/#void)
- [@sizeOf](https://ziglang.org/documentation/0.17.1/#sizeOf)
- [@typeInfo](https://ziglang.org/documentation/0.17.1/#typeInfo)
- [std.AutoHashMapUnmanaged](https://ziglang.org/documentation/0.17.1/std/#std.AutoHashMapUnmanaged)
- [std.array_hash_map.Auto](https://ziglang.org/documentation/0.17.1/std/#std.array_hash_map.Auto)
- [std.array_hash_map.Custom](https://ziglang.org/documentation/0.17.1/std/#std.array_hash_map.Custom)
- [std.MultiArrayList](https://ziglang.org/documentation/0.17.1/std/#std.MultiArrayList)
- [std.ArrayList](https://ziglang.org/documentation/0.17.1/std/#std.ArrayList)
- [std.lang.Type.Struct](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Struct)
- [std.testing.FailingAllocator](https://ziglang.org/documentation/0.17.1/std/#std.testing.FailingAllocator)

## Done When

- `zig build test -Dmodule=14 -Dtask=10` passes.
