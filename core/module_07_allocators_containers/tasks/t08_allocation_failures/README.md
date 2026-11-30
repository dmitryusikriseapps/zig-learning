# T08: Allocation Failures

## Description

Keep a registry consistent and leak-free under every possible allocation failure, and count leaks with a safety-checking allocator.

## Requirements

- `Registry` has the field `names: std.ArrayList([]u8) = .empty`, holding registry-owned copies of names in insertion order.
- `deinit(self: *Registry, gpa: Allocator) void` frees every name and the list.
- `add(self: *Registry, gpa: Allocator, name: []const u8) Allocator.Error!void` appends a copy of `name`.
- `addAll(self: *Registry, gpa: Allocator, names: []const []const u8) Allocator.Error!void` appends copies of all `names`, or none of them.
- `remove(self: *Registry, gpa: Allocator, name: []const u8) bool` removes and frees the first name equal to `name`, keeps the order of the others and returns whether a name was removed.
- `contains(self: *const Registry, name: []const u8) bool` returns whether `name` is registered.
- `count(self: *const Registry) usize` returns the number of names.
- On `error.OutOfMemory`, `add` and `addAll` leave the registry unchanged and leak nothing.
- `leakCount(backing: Allocator, allocations: usize, frees: usize) Allocator.Error!usize` creates a `std.heap.SafeAllocator` over `backing`, makes `allocations` allocations of 16 bytes, frees the first `frees` of them, and returns the number of leaks reported when the `SafeAllocator` is deinitialized, without logging them. It returns `error.OutOfMemory` when an allocation fails and leaves no memory of `backing` allocated. Callers guarantee `frees <= allocations`.

## Docs

- [errdefer](https://ziglang.org/documentation/0.17.1/#errdefer)
- [Heap Allocation Failure](https://ziglang.org/documentation/0.17.1/#Heap-Allocation-Failure)
- [Report Memory Leaks](https://ziglang.org/documentation/0.17.1/#Report-Memory-Leaks)
- [std.testing.checkAllAllocationFailures](https://ziglang.org/documentation/0.17.1/std/#std.testing.checkAllAllocationFailures)
- [std.testing.FailingAllocator](https://ziglang.org/documentation/0.17.1/std/#std.testing.FailingAllocator)
- [std.heap.SafeAllocator](https://ziglang.org/documentation/0.17.1/std/#std.heap.SafeAllocator)
- [std.array_list.Aligned](https://ziglang.org/documentation/0.17.1/std/#std.array_list.Aligned)

## Done When

- `zig build test -Dmodule=07 -Dtask=08` passes.
