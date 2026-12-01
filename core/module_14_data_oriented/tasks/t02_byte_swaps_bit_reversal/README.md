# T02: Byte Swaps and Bit Reversal

## Description

Reorder the bytes and bits of integers with `@byteSwap` and `@bitReverse`, including a bit-reversal permutation of an array.

## Requirements

- `toBig(comptime T: type, value: T) T` returns `value` with its bytes in big-endian order: on a little-endian target the bytes are swapped, on a big-endian target `value` is unchanged. `T` is an unsigned integer type whose bit count is a multiple of `8`. The byte order comes from `@import("builtin").cpu.arch`.
- `swapAll(comptime T: type, values: []T) void` reverses the byte order of every element of `values` in place.
- `mirrorBytes(value: u32) u32` reverses the bit order inside each of the four bytes and keeps the bytes in place, so `0x01020304` becomes `0x8040C020`.
- `isBitPalindrome(value: u16) bool` returns whether the 16 bits of `value` read the same from both ends.
- `reverseLowBits(value: u32, count: u6) u32` returns the lowest `count` bits of `value` in reverse order, as the lowest `count` bits of the result; all other bits are `0`. `count` is `0` to `32`; `0` returns `0`.
- `bitReversalPermute(items: []u32) error{NotPowerOfTwo}!void` swaps every item at index `i` with the item at index `reverseLowBits(i, k)`, where `items.len == 2^k`, so every pair is swapped once. A length that is `0` or not a power of two returns `error.NotPowerOfTwo` and leaves `items` unchanged.

## Docs

- [@byteSwap](https://ziglang.org/documentation/0.17.1/#byteSwap)
- [@bitReverse](https://ziglang.org/documentation/0.17.1/#bitReverse)
- [@popCount](https://ziglang.org/documentation/0.17.1/#popCount)
- [@ctz](https://ziglang.org/documentation/0.17.1/#ctz)
- [Compile Variables](https://ziglang.org/documentation/0.17.1/#Compile-Variables)
- [std.Target.Cpu.Arch.endian](https://ziglang.org/documentation/0.17.1/std/#std.Target.Cpu.Arch.endian)
- [std.mem.swap](https://ziglang.org/documentation/0.17.1/std/#std.mem.swap)

## Done When

- `zig build test -Dmodule=14 -Dtask=02` passes.
