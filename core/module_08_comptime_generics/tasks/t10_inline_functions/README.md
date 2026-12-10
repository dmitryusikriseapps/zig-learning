# T10: Inline Functions

## Description

Write `inline` functions whose results stay comptime-known, and a function that takes a different
path at compile time than at runtime.

## Requirements

- `alignForward(value: usize, alignment: usize) usize` returns the smallest multiple of `alignment`
  that is `>= value`. Callers guarantee `alignment` is a power of two and the result fits in
  `usize`.
- `percentOf(part: u64, whole: u64) u7` returns `part * 100 / whole` rounded down and limited to
  `100`; `whole == 0` returns `0`. Callers guarantee `part * 100` fits in `u64`.
- `alignForward` and `percentOf` are `inline fn`s without `comptime` parameters. Called with
  comptime-known arguments, they return a comptime-known result even in runtime code, so
  `const n = alignForward(13, 8);` can be used as an array length; with a runtime argument the
  result is runtime-known. The tests check both.
- Their bodies use only operators, builtins and control flow: a call to a regular function, such as
  `std.math.clamp`, runs at runtime and makes the result runtime-known again.
- `filled(byte: u8, count: usize) [count]u8` returns `count` copies of `byte`. The stub declares it
  `inline`, which lets the return type use the non-`comptime` parameter `count`; callers pass a
  comptime-known `count`. With a comptime-known `byte` the result is comptime-known.
- `reverseBits(byte: u8) u8` returns `byte` with its bit order reversed (bit `0` becomes bit `7`).
  It is a `noinline fn`, so it stays a real function with an address: the tests call it through a
  `*const fn (u8) u8`.
- `reverse_table: [256]u8` holds `reverseBits(i)` at index `i`. It is built at compile time by
  calling `reverseBits`.
- `reverseBits` picks its path with `@inComptime()`: at compile time it computes the result bit by
  bit; at runtime it returns `reverse_table[byte]` and adds `1` to `table_lookups`. Reading the
  table at compile time would make `reverse_table` depend on itself, and a runtime variable such as
  `table_lookups` cannot be touched at compile time.

## Docs

- [inline fn](https://ziglang.org/documentation/0.17.1/#inline-fn)
- [Inline Is Not A Hint](https://ziglang.org/documentation/0.17.1/#Inline-Is-Not-A-Hint)
- [@inComptime](https://ziglang.org/documentation/0.17.1/#inComptime)
- [Functions](https://ziglang.org/documentation/0.17.1/#Functions)
- [Keyword Reference](https://ziglang.org/documentation/0.17.1/#Keyword-Reference) (`noinline`)
- [Compile-Time Parameters](https://ziglang.org/documentation/0.17.1/#Compile-Time-Parameters)
- [Compile-Time Expressions](https://ziglang.org/documentation/0.17.1/#Compile-Time-Expressions)
- [@setEvalBranchQuota](https://ziglang.org/documentation/0.17.1/#setEvalBranchQuota)
- [@splat](https://ziglang.org/documentation/0.17.1/#splat)
- [@min](https://ziglang.org/documentation/0.17.1/#min)

## Done When

- `zig build test -Dmodule=08 -Dtask=10` passes.
