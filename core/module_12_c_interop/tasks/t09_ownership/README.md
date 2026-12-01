# T09: Ownership Across the Boundary

## Description

Move strings between Zig and C allocators: copy C-allocated results into Zig memory, borrow them without copying, and hand Zig-allocated memory to C to free.

## Requirements

- `c/api.h` declares the C functions and is available as `@import("c")`.
- `join(gpa: Allocator, words: []const []const u8, separator: u8) Allocator.Error![]u8` returns a caller-owned copy of the result of `text_join`. The zero-terminated copies of `words` that C needs are allocated with `gpa` and freed before returning, and the C result is freed with `text_free`. A `NULL` result returns `error.OutOfMemory`.
- `CText` owns a string allocated by C:
  - `CText.repeat(text: [:0]const u8, times: usize) error{OutOfMemory}!CText` returns the result of `text_repeat` without copying it, or `error.OutOfMemory` for `NULL`.
  - `slice(self: CText) []const u8` returns the bytes before the terminating `0`.
  - `toOwned(self: *CText, gpa: Allocator) Allocator.Error![]u8` returns a caller-owned copy and frees the C string. On `error.OutOfMemory`, `self` still owns the C string.
  - `deinit(self: *CText) void` frees the C string with `text_free`.
- `giveToC(text: []const u8) error{OutOfMemory}!usize` copies `text` into zero-terminated memory from `std.heap.c_allocator`, passes it to `text_consume`, which frees it with `free`, and returns the length C reports.
- No function leaks Zig or C memory, also when an allocation fails.

## Docs

- [Lifetime and Ownership](https://ziglang.org/documentation/0.17.1/#Lifetime-and-Ownership)
- [Choosing an Allocator](https://ziglang.org/documentation/0.17.1/#Choosing-an-Allocator)
- [C](https://ziglang.org/documentation/0.17.1/#C)
- [Sentinel-Terminated Pointers](https://ziglang.org/documentation/0.17.1/#Sentinel-Terminated-Pointers)
- [errdefer](https://ziglang.org/documentation/0.17.1/#errdefer)
- [std.heap.c_allocator](https://ziglang.org/documentation/0.17.1/std/#std.heap.c_allocator)
- [std.mem.span](https://ziglang.org/documentation/0.17.1/std/#std.mem.span)
- [std.mem.Allocator.dupeSentinel](https://ziglang.org/documentation/0.17.1/std/#std.mem.Allocator.dupeSentinel)
- [std.testing.checkAllAllocationFailures](https://ziglang.org/documentation/0.17.1/std/#std.testing.checkAllAllocationFailures)

## Done When

- `zig build test -Dmodule=12 -Dtask=09` passes.
