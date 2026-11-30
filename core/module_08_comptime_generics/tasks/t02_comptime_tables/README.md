# T02: Comptime Tables

## Description

Answer lookups from tables that are computed entirely at compile time.

## Requirements

- `squareOf(n: u8) u16` returns `n * n`, read from a `[256]u16` table.
- `bitsSet(byte: u8) u4` returns the number of `1` bits in `byte`, read from a `[256]u4` table.
- `fibonacci(n: u7) u64` returns the `n`-th Fibonacci number (`fibonacci(0) == 0`, `fibonacci(1) == 1`), read from a table of the first 94 values. Callers guarantee `n <= 93`.
- `crc8(data: []const u8) u8` returns the CRC-8 of `data` with polynomial `0x07`, initial value `0`, no reflection and no final XOR, processing one byte per lookup in a `[256]u8` table. `crc8("123456789\") == 0xF4`.
- Every table is a namespace-level constant built in a `comptime` block; no function computes a table entry at runtime.

## Docs

- [Compile-Time Variables](https://ziglang.org/documentation/0.17.1/#Compile-Time-Variables)
- [Compile-Time Expressions](https://ziglang.org/documentation/0.17.1/#Compile-Time-Expressions)
- [comptime](https://ziglang.org/documentation/0.17.1/#comptime)
- [Blocks](https://ziglang.org/documentation/0.17.1/#Blocks)
- [@setEvalBranchQuota](https://ziglang.org/documentation/0.17.1/#setEvalBranchQuota)
- [@popCount](https://ziglang.org/documentation/0.17.1/#popCount)

## Done When

- `zig build test -Dmodule=08 -Dtask=02` passes.
