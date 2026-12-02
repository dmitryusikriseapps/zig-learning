# T04: Integer Division

## Description

Divide signed and unsigned integers with each rounding mode Zig offers.

## Requirements

- `divideTrunc(a: i32, b: i32) i32` returns `a / b` rounded toward zero.
- `divideFloor(a: i32, b: i32) i32` returns `a / b` rounded toward negative infinity.
- `divideCeil(a: i32, b: i32) i32` returns `a / b` rounded toward positive infinity.
- `remainder(a: i32, b: i32) i32` returns the remainder of `divideTrunc(a, b)`; a non-zero result has the sign of `a`.
- `modulo(a: i32, b: i32) i32` returns the remainder of `divideFloor(a, b)`; a non-zero result has the sign of `b`.
- `pagesNeeded(bytes: u64, page_size: u64) u64` returns the number of `page_size`-byte pages needed to hold `bytes`
  bytes, without overflowing for any `bytes`.
- Callers guarantee `b != 0`, `page_size != 0` and never pass `a == -2_147_483_648` with `b == -1`.

## Docs

- [Table of Operators](https://ziglang.org/documentation/0.17.1/#Table-of-Operators)
- [@divTrunc](https://ziglang.org/documentation/0.17.1/#divTrunc)
- [@divFloor](https://ziglang.org/documentation/0.17.1/#divFloor)
- [@divCeil](https://ziglang.org/documentation/0.17.1/#divCeil)
- [@rem](https://ziglang.org/documentation/0.17.1/#rem)
- [@mod](https://ziglang.org/documentation/0.17.1/#mod)
- [Division by Zero](https://ziglang.org/documentation/0.17.1/#Division-by-Zero)

## Done When

- `zig build test -Dmodule=01 -Dtask=04` passes.
