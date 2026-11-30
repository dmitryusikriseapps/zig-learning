# T09: Generic Matrix

## Description

Implement a matrix type whose element type and dimensions are compile-time parameters, so dimension mismatches cannot compile.

## Requirements

- `Matrix(comptime T: type, comptime rows: usize, comptime cols: usize) type` returns a struct with the field `data: [rows][cols]T`, stored row by row. `T` is any integer or float type.
- `identity() Self` returns the identity matrix. Calling it on a matrix type with `rows != cols` is a compile error.
- `get(self, row: usize, col: usize) T` returns the element at `row`, `col`.
- `set(self: *Self, row: usize, col: usize, value: T) void` replaces the element at `row`, `col`.
- `add(self, other: Self) Self` returns the element-wise sum.
- `scale(self, factor: T) Self` returns every element multiplied by `factor`.
- `transpose(self) Matrix(T, cols, rows)` returns the transposed matrix.
- `multiply(self, comptime n: usize, other: Matrix(T, cols, n)) Matrix(T, rows, n)` returns the matrix product `self * other`.
- Callers guarantee indices are in bounds and results fit in `T`.

## Docs

- [Generic Data Structures](https://ziglang.org/documentation/0.17.1/#Generic-Data-Structures)
- [Compile-Time Parameters](https://ziglang.org/documentation/0.17.1/#Compile-Time-Parameters)
- [Multidimensional Arrays](https://ziglang.org/documentation/0.17.1/#Multidimensional-Arrays)
- [@compileError](https://ziglang.org/documentation/0.17.1/#compileError)
- [@This](https://ziglang.org/documentation/0.17.1/#This)
- [for](https://ziglang.org/documentation/0.17.1/#for)

## Done When

- `zig build test -Dmodule=08 -Dtask=09` passes.
