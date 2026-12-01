# T04: C Pointers

## Description

Call translated C functions whose parameters and results are C pointers, and convert between C pointers, slices, optional pointers and indexes.

## Requirements

- `c/api.h` declares the C functions and is available as `@import("c")`.
- `sum(values: []const c_int) i64` returns `sum_ints` of `values`, passing `NULL` for an empty slice.
- `find(values: []c_int, needle: c_int) ?*c_int` returns the pointer from `find_int`, or `null` when C returns `NULL`. Writing through the pointer changes `values`.
- `indexOf(values: []c_int, needle: c_int) ?usize` returns the index of the element `find_int` points to, computed from the two addresses, or `null`.
- `maxIndex(values: []const c_int) ?usize` returns the index of the element `max_element` points to, or `null` for an empty slice.
- `fillRange(out: []c_int, start: c_int, step: c_int) void` fills `out` with `fill_range`.
- `swap(a: *c_int, b: *c_int) void` swaps the two values with `swap_ints`.
- `staticTable() []const c_int` returns the C static table as a slice of the length C reports.

## Docs

- [C Pointers](https://ziglang.org/documentation/0.17.1/#C-Pointers)
- [C](https://ziglang.org/documentation/0.17.1/#C)
- [Pointers](https://ziglang.org/documentation/0.17.1/#Pointers)
- [Optional Pointers](https://ziglang.org/documentation/0.17.1/#Optional-Pointers)
- [Type Coercion: Slices, Arrays and Pointers](https://ziglang.org/documentation/0.17.1/#Type-Coercion-Slices-Arrays-and-Pointers)
- [@intFromPtr](https://ziglang.org/documentation/0.17.1/#intFromPtr)
- [@sizeOf](https://ziglang.org/documentation/0.17.1/#sizeOf)

## Done When

- `zig build test -Dmodule=12 -Dtask=04` passes.
