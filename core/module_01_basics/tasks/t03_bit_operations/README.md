# T03: Bit Operations

## Description

Inspect and change individual bits of a `u32`.

## Requirements

- `setBit(value: u32, index: u5) u32` returns `value` with bit `index` set to `1`.
- `clearBit(value: u32, index: u5) u32` returns `value` with bit `index` set to `0`.
- `toggleBit(value: u32, index: u5) u32` returns `value` with bit `index` flipped.
- `isBitSet(value: u32, index: u5) bool` returns whether bit `index` of `value` is `1`.
- `countOnes(value: u32) u6` returns the number of `1` bits in `value`.
- `lowestSetBit(value: u32) u6` returns the index of the lowest `1` bit, or `32` when `value` is `0`.
- `bitWidth(value: u32) u6` returns the number of bits needed to represent `value`, or `0` when `value` is `0`.
- `swapHalves(value: u32) u32` returns `value` with its upper and lower 16 bits swapped.
- Bit `0` is the least significant bit.

## Docs

- [Table of Operators](https://ziglang.org/documentation/0.17.1/#Table-of-Operators)
- [Integers](https://ziglang.org/documentation/0.17.1/#Integers)
- [@as](https://ziglang.org/documentation/0.17.1/#as)
- [@popCount](https://ziglang.org/documentation/0.17.1/#popCount)
- [@ctz](https://ziglang.org/documentation/0.17.1/#ctz)
- [@clz](https://ziglang.org/documentation/0.17.1/#clz)

## Done When

- `zig build test -Dmodule=01 -Dtask=03` passes.
