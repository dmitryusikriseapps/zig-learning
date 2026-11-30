# T07: Buffer Allocators

## Description

Serve allocations from caller-provided byte buffers and handle running out of space.

## Requirements

- `splitIntoBuffer(buffer: []u8, text: []const u8, delimiter: u8) Allocator.Error![]const []const u8` splits `text` on every `delimiter` into slices of `text` and returns them in a slice allocated from `buffer` through a `std.heap.FixedBufferAllocator`. Empty `text` gives one empty part. It uses at most `parts * @sizeOf([]const u8)` bytes of a suitably aligned `buffer` and returns `error.OutOfMemory` when `buffer` is too small.
- `countAllocations(buffer: []u8, item_len: usize) usize` returns how many `item_len`-byte allocations of `u8` a `std.heap.FixedBufferAllocator` over `buffer` serves before it returns `error.OutOfMemory`. Callers guarantee `item_len > 0`.
- `countDistinct(scratch: []u8, fallback: Allocator, values: []const u32) Allocator.Error!usize` returns the number of distinct values in `values`. It allocates temporary memory through a `std.heap.BufferFirstAllocator` that uses `scratch` first and `fallback` only when `scratch` is exhausted, frees everything before returning, and returns `error.OutOfMemory` when both are exhausted.

## Docs

- [Choosing an Allocator](https://ziglang.org/documentation/0.17.1/#Choosing-an-Allocator)
- [Heap Allocation Failure](https://ziglang.org/documentation/0.17.1/#Heap-Allocation-Failure)
- [std.heap.FixedBufferAllocator](https://ziglang.org/documentation/0.17.1/std/#std.heap.FixedBufferAllocator)
- [std.heap.BufferFirstAllocator](https://ziglang.org/documentation/0.17.1/std/#std.heap.BufferFirstAllocator)
- [std.AutoHashMapUnmanaged](https://ziglang.org/documentation/0.17.1/std/#std.AutoHashMapUnmanaged)
- [std.mem.splitScalar](https://ziglang.org/documentation/0.17.1/std/#std.mem.splitScalar)
- [std.mem.countScalar](https://ziglang.org/documentation/0.17.1/std/#std.mem.countScalar)

## Done When

- `zig build test -Dmodule=07 -Dtask=07` passes.
