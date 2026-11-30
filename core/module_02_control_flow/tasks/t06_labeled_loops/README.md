# T06: Labeled Loops

## Description

Leave or restart outer loops from inside nested loops with labeled `break` and `continue`.

## Requirements

- `countPrimesBelow(limit: u32) u32` returns the number of primes `p` with `p < limit`.
- `firstPairStart(values: []const i32, target: i32) usize` returns the index `i` of the first pair `i < j` with `values[i] + values[j] == target`, searching `i` in ascending order and `j` in ascending order for each `i`; it returns `values.len` when no pair exists. The sum never overflows.
- `countRowsWithoutZero(rows: []const []const i32) usize` returns the number of rows that contain no `0`; an empty row contains no `0`.

## Docs

- [Labeled for](https://ziglang.org/documentation/0.17.1/#Labeled-for)
- [Labeled while](https://ziglang.org/documentation/0.17.1/#Labeled-while)
- [for](https://ziglang.org/documentation/0.17.1/#for)
- [while](https://ziglang.org/documentation/0.17.1/#while)
- [Slices](https://ziglang.org/documentation/0.17.1/#Slices)

## Done When

- `zig build test -Dmodule=02 -Dtask=06` passes.
