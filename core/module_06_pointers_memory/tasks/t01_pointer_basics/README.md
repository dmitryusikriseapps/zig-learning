# T01: Pointer Basics

## Description

Read and modify caller variables through single-item pointers.

## Requirements

- `swap(a: *i32, b: *i32) void` exchanges the values `a` and `b` point to.
- `increment(counter: *u32) void` adds `1` to the value `counter` points to; `4_294_967_295` becomes `0`.
- `addInto(target: *i64, value: *const i64) void` adds the value `value` points to into the value `target` points to. Callers guarantee no overflow.
- `sortTwo(a: *i32, b: *i32) void` reorders the two values so that `a.*` is less than or equal to `b.*`.
- `isSameVariable(a: *const i32, b: *const i32) bool` returns whether `a` and `b` point to the same variable.
- `swap` and `sortTwo` leave the values unchanged when both pointers point to the same variable.

## Docs

- [Pointers](https://ziglang.org/documentation/0.17.1/#Pointers)
- [Table of Operators](https://ziglang.org/documentation/0.17.1/#Table-of-Operators)
- [Pass-by-value Parameters](https://ziglang.org/documentation/0.17.1/#Pass-by-value-Parameters)
- [std.mem.swap](https://ziglang.org/documentation/0.17.1/std/#std.mem.swap)

## Done When

- `zig build test -Dmodule=06 -Dtask=01` passes.
