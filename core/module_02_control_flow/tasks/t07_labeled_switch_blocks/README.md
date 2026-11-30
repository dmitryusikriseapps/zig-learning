# T07: Labeled Switch and Blocks

## Description

Produce values from labeled blocks and drive text state machines with a labeled `switch`.

## Requirements

- `classifyTriangle(a: u32, b: u32, c: u32) u8` returns `'n'` when a side is `0` or the longest side is not shorter than the sum of the other two, `'e'` when all sides are equal, `'i'` when exactly two sides are equal and `'s'` otherwise. The side sums never overflow.
- `countWords(text: []const u8) usize` returns the number of maximal runs of bytes that are not `' '`, `'\t'`, `'\n'` or `'\r'`.
- `isDecimalNumber(text: []const u8) bool` returns whether `text` is an optional `'-'`, one or more ASCII digits, and optionally a `'.'` followed by one or more ASCII digits, with nothing else.

## Docs

- [Blocks](https://ziglang.org/documentation/0.17.1/#Blocks)
- [Labeled switch](https://ziglang.org/documentation/0.17.1/#Labeled-switch)
- [switch](https://ziglang.org/documentation/0.17.1/#switch)
- [for](https://ziglang.org/documentation/0.17.1/#for)

## Done When

- `zig build test -Dmodule=02 -Dtask=07` passes.
