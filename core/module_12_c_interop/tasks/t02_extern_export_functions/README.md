# T02: Extern and Export Functions

## Description

Call functions from a vendored C file and from libc through `extern` declarations, including variadic ones, and export a Zig function that the C code calls back.

## Requirements

- `c/mathlib.c` is compiled into the task and defines these functions; declare each one in `solution.zig` with `extern`, without `@import("c")`:
  - `int clamp_int(int value, int lo, int hi)`
  - `double average(const double *values, size_t count)`, which returns `0.0` when `count` is `0`
  - `uint32_t checksum(const uint8_t *bytes, size_t len)`
  - `int sum_ints(int count, ...)`, which sums `count` variadic `int` arguments
  - `long long sum_scaled(const int *values, size_t len)`, which sums `zig_scale(values[i])`
- The `extern` declarations of `average` and `checksum` do not clash with the public Zig functions of the same names.
- `clamp(value: i32, lo: i32, hi: i32) i32` returns `clamp_int(value, lo, hi)`.
- `average(values: []const f64) f64` returns `average` of `values`.
- `checksum(bytes: []const u8) u32` returns `checksum` of `bytes`.
- `sum3(a: i32, b: i32, c: i32) i32` returns `sum_ints(3, a, b, c)`.
- `formatPair(buf: []u8, name: [:0]const u8, value: i32) error{NoSpaceLeft}![]u8` writes `<name>=<value>` into `buf` with libc `snprintf` and returns the written part of `buf`. Output that does not fit together with its terminating `0` byte returns `error.NoSpaceLeft`.
- `zig_scale(value: c_int) c_int` is public and exported with the C calling convention under the symbol name `zig_scale` and returns `value * 3`.
- `sumScaled(values: []const c_int) i64` returns `sum_scaled` of `values`.

## Docs

- [C](https://ziglang.org/documentation/0.17.1/#C)
- [C Type Primitives](https://ziglang.org/documentation/0.17.1/#C-Type-Primitives)
- [C Variadic Functions](https://ziglang.org/documentation/0.17.1/#C-Variadic-Functions)
- [Exporting a C Library](https://ziglang.org/documentation/0.17.1/#Exporting-a-C-Library)
- [Mixing Object Files](https://ziglang.org/documentation/0.17.1/#Mixing-Object-Files)
- [@export](https://ziglang.org/documentation/0.17.1/#export)
- [@extern](https://ziglang.org/documentation/0.17.1/#extern)
- [Functions](https://ziglang.org/documentation/0.17.1/#Functions)

## Done When

- `zig build test -Dmodule=12 -Dtask=02` passes.
