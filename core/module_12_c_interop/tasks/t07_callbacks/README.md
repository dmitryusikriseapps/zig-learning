# T07: Callbacks

## Description

Pass Zig functions with the C calling convention to C as callbacks, and reach Zig state from them through a `void *` context.

## Requirements

- `c/api.h` declares the C functions and callback types and is available as `@import("c")`.
- `sum(values: []const c_int) i64` returns the sum of `values`, added up by a callback passed to `visit_ints`.
- `countAbove(values: []const c_int, threshold: c_int) usize` returns the number of values greater than `threshold`, counted by `count_if` with a predicate that reads `threshold` from the context.
- `countInRange(values: []const c_int, lo: c_int, hi: c_int) usize` returns the number of values in `lo...hi`, counted by `count_if` with a context that holds both bounds.
- `sortDescending(values: []c_int) void` sorts `values` from largest to smallest with `sort_ints`.
- `collectEven(gpa: Allocator, values: []const c_int) Allocator.Error![]c_int` returns a caller-owned slice of the even values in order, collected by a callback passed to `visit_ints`. The callback cannot return an error, so the first allocation failure is stored in the context, later values are skipped, and `collectEven` returns `error.OutOfMemory` without leaking.

## Docs

- [Functions](https://ziglang.org/documentation/0.17.1/#Functions)
- [C](https://ziglang.org/documentation/0.17.1/#C)
- [C Pointers](https://ziglang.org/documentation/0.17.1/#C-Pointers)
- [@ptrCast](https://ziglang.org/documentation/0.17.1/#ptrCast)
- [@alignCast](https://ziglang.org/documentation/0.17.1/#alignCast)
- [std.lang.CallingConvention](https://ziglang.org/documentation/0.17.1/std/#std.lang.CallingConvention)
- [std.ArrayList](https://ziglang.org/documentation/0.17.1/std/#std.ArrayList)
- [std.testing.checkAllAllocationFailures](https://ziglang.org/documentation/0.17.1/std/#std.testing.checkAllAllocationFailures)

## Done When

- `zig build test -Dmodule=12 -Dtask=07` passes.
