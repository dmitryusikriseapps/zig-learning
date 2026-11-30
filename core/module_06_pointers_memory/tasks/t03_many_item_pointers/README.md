# T03: Many-Item Pointers

## Description

Walk and modify memory through many-item pointers that carry no length.

## Requirements

- `sumMany(ptr: [*]const u32, len: usize) u64` returns the sum of the `len` items starting at `ptr`.
- `fillMany(ptr: [*]u8, len: usize, value: u8) void` writes `value` into the `len` items starting at `ptr`.
- `reverseMany(ptr: [*]i32, len: usize) void` reverses the order of the `len` items starting at `ptr` in place.
- `advance(ptr: [*]const u16, offset: usize) [*]const u16` returns the pointer to the item `offset` items after `ptr`.
- `distance(start: [*]const u16, end: [*]const u16) usize` returns the number of items from `start` to `end`. Callers guarantee both point into the same array and `start` is not after `end`.
- `toSlice(ptr: [*]const u8, len: usize) []const u8` returns the slice of the `len` items starting at `ptr`.
- `len == 0` is valid for every function and touches no memory.

## Docs

- [Pointers](https://ziglang.org/documentation/0.17.1/#Pointers)
- [Slices](https://ziglang.org/documentation/0.17.1/#Slices)
- [@intFromPtr](https://ziglang.org/documentation/0.17.1/#intFromPtr)
- [@sizeOf](https://ziglang.org/documentation/0.17.1/#sizeOf)
- [Table of Operators](https://ziglang.org/documentation/0.17.1/#Table-of-Operators)

## Done When

- `zig build test -Dmodule=06 -Dtask=03` passes.
