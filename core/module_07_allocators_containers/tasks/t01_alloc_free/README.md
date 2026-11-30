# T01: Alloc and Free

## Description

Allocate slices and single items on the heap and hand their ownership to the caller.

## Requirements

- `duplicate(gpa: Allocator, text: []const u8) Allocator.Error![]u8` returns a caller-owned copy of `text`.
- `repeatByte(gpa: Allocator, byte: u8, count: usize) Allocator.Error![]u8` returns a caller-owned slice of `count` bytes, each equal to `byte`.
- `sequence(gpa: Allocator, start: i64, len: usize) Allocator.Error![]i64` returns a caller-owned slice `start, start + 1, ..., start + len - 1`.
- `createCounter(gpa: Allocator, initial: u32) Allocator.Error!*u32` returns a caller-owned pointer to a `u32` holding `initial`.
- `destroyCounter(gpa: Allocator, counter: *u32) void` frees a pointer returned by `createCounter`.
- `grow(gpa: Allocator, old: []u8, new_len: usize, fill: u8) Allocator.Error![]u8` takes ownership of `old` and returns a caller-owned slice of `new_len` bytes that keeps the first `@min(old.len, new_len)` bytes of `old` and sets every byte after them to `fill`. On `error.OutOfMemory`, the caller still owns `old`.
- Every function returns `error.OutOfMemory` when an allocation fails and leaks nothing.

## Docs

- [Memory](https://ziglang.org/documentation/0.17.1/#Memory)
- [Lifetime and Ownership](https://ziglang.org/documentation/0.17.1/#Lifetime-and-Ownership)
- [Heap Allocation Failure](https://ziglang.org/documentation/0.17.1/#Heap-Allocation-Failure)
- [std.mem.Allocator.alloc](https://ziglang.org/documentation/0.17.1/std/#std.mem.Allocator.alloc)
- [std.mem.Allocator.free](https://ziglang.org/documentation/0.17.1/std/#std.mem.Allocator.free)
- [std.mem.Allocator.dupe](https://ziglang.org/documentation/0.17.1/std/#std.mem.Allocator.dupe)
- [std.mem.Allocator.create](https://ziglang.org/documentation/0.17.1/std/#std.mem.Allocator.create)
- [std.mem.Allocator.destroy](https://ziglang.org/documentation/0.17.1/std/#std.mem.Allocator.destroy)
- [std.mem.Allocator.realloc](https://ziglang.org/documentation/0.17.1/std/#std.mem.Allocator.realloc)
- [std.testing.failing_allocator](https://ziglang.org/documentation/0.17.1/std/#std.testing.failing_allocator)

## Done When

- `zig build test -Dmodule=07 -Dtask=01` passes.
