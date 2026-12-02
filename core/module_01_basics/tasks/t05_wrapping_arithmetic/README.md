# T05: Wrapping Arithmetic

## Description

Compute ticket counters and FNV-1a hashes with arithmetic that wraps around on overflow.

## Requirements

- `nextTicket(ticket: u8) u8` returns `ticket + 1`; `255` is followed by `0`.
- `previousTicket(ticket: u8) u8` returns `ticket - 1`; `0` is preceded by `255`.
- `negate(value: i8) i8` returns `-value`; the negation of `-128` is `-128`.
- `fnv1aStep(hash: u32, byte: u8) u32` returns `(hash XOR byte) * 16777619` modulo 2^32.
- `fnv1a3(a: u8, b: u8, c: u8) u32` returns the 32-bit FNV-1a hash of the bytes `a`, `b`, `c`, starting from the offset
  basis `2166136261` and applying `fnv1aStep` once per byte.
- No function invokes integer-overflow Illegal Behavior for any input.

## Docs

- [Wrapping Operations](https://ziglang.org/documentation/0.17.1/#Wrapping-Operations)
- [Table of Operators](https://ziglang.org/documentation/0.17.1/#Table-of-Operators)
- [Integer Overflow](https://ziglang.org/documentation/0.17.1/#Integer-Overflow)
- [Integer Literals](https://ziglang.org/documentation/0.17.1/#Integer-Literals)

## Done When

- `zig build test -Dmodule=01 -Dtask=05` passes.
