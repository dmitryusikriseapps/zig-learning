# T02: Matrix Operations

## Description

Build, transpose and multiply small matrices stored as multidimensional arrays.

## Requirements

- `identity() [3][3]i32` returns the 3×3 identity matrix.
- `transpose(m: [3][3]i32) [3][3]i32` returns `m` with rows and columns swapped.
- `transposeRect(m: [2][3]i32) [3][2]i32` returns the 3×2 transpose of the 2×3 matrix `m`.
- `multiply(a: [3][3]i32, b: [3][3]i32) [3][3]i32` returns the matrix product `a × b`.
- `trace(m: [3][3]i32) i32` returns the sum of the main diagonal of `m`.
- `rowSums(m: [3][3]i32) [3]i32` returns the sum of each row of `m`.
- `m[r][c]` is the element in row `r` and column `c`.
- Callers guarantee no result overflows `i32`.

## Docs

- [Multidimensional Arrays](https://ziglang.org/documentation/0.17.1/#Multidimensional-Arrays)
- [Arrays](https://ziglang.org/documentation/0.17.1/#Arrays)
- [@splat](https://ziglang.org/documentation/0.17.1/#splat)
- [for](https://ziglang.org/documentation/0.17.1/#for)

## Done When

- `zig build test -Dmodule=05 -Dtask=02` passes.
