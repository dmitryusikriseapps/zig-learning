# T03: String Building

## Description

Build new strings from parts and manage slices whose items are allocations of their own.

## Requirements

- `join(gpa: Allocator, parts: []const []const u8, separator: []const u8) Allocator.Error![]u8` returns a caller-owned string of `parts` with `separator` between neighbours; no parts give an empty string.
- `initials(gpa: Allocator, parts: []const []const u8) Allocator.Error![]u8` returns a caller-owned string of the first byte of every non-empty part, in order.
- `duplicateAll(gpa: Allocator, parts: []const []const u8) Allocator.Error![][]u8` returns a caller-owned slice of caller-owned copies of `parts`.
- `freeAll(gpa: Allocator, parts: [][]u8) void` frees every item of `parts` and then `parts` itself.
- Every function returns `error.OutOfMemory` when an allocation fails and leaks nothing, including copies made before the failure.

## Docs

- [errdefer](https://ziglang.org/documentation/0.17.1/#errdefer)
- [Lifetime and Ownership](https://ziglang.org/documentation/0.17.1/#Lifetime-and-Ownership)
- [std.ArrayList](https://ziglang.org/documentation/0.17.1/std/#std.ArrayList)
- [std.mem.join](https://ziglang.org/documentation/0.17.1/std/#std.mem.join)
- [std.mem.Allocator.dupe](https://ziglang.org/documentation/0.17.1/std/#std.mem.Allocator.dupe)
- [std.mem.Allocator.alloc](https://ziglang.org/documentation/0.17.1/std/#std.mem.Allocator.alloc)
- [std.testing.FailingAllocator](https://ziglang.org/documentation/0.17.1/std/#std.testing.FailingAllocator)

## Done When

- `zig build test -Dmodule=07 -Dtask=03` passes.
