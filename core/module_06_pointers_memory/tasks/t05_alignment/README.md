# T05: Alignment

## Description

Query type alignments and check and round addresses to alignment boundaries.

## Requirements

- `naturalAlignments() [4]usize` returns the alignments of `u8`, `u16`, `u32` and `u64`, in that order.
- `alignUp(address: usize, alignment: usize) usize` returns the smallest multiple of `alignment` that is greater than or equal to `address`. Callers guarantee `alignment` is a power of two and the result fits in `usize`.
- `paddingFor(address: usize, alignment: usize) usize` returns the number of bytes to add to `address` to reach `alignUp(address, alignment)`.
- `isAddressAligned(ptr: *const u8, alignment: usize) bool` returns whether the address of `ptr` is a multiple of `alignment`. Callers guarantee `alignment` is a power of two.
- `firstAlignedIndex(bytes: []const u8, alignment: usize) usize` returns the index of the first element of `bytes` whose address is a multiple of `alignment`, or `bytes.len` when there is none. Callers guarantee `alignment` is a power of two.

## Docs

- [Alignment](https://ziglang.org/documentation/0.17.1/#Alignment)
- [@alignOf](https://ziglang.org/documentation/0.17.1/#alignOf)
- [@intFromPtr](https://ziglang.org/documentation/0.17.1/#intFromPtr)
- [std.mem.alignForward](https://ziglang.org/documentation/0.17.1/std/#std.mem.alignForward)
- [std.mem.isAligned](https://ziglang.org/documentation/0.17.1/std/#std.mem.isAligned)

## Done When

- `zig build test -Dmodule=06 -Dtask=05` passes.
