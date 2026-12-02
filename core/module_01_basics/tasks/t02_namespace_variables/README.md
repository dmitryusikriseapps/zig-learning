# T02: Namespace Variables

## Description

Keep a running tally in mutable namespace-level variables.

## Requirements

- `pub var total: u64 = 0;` holds the sum of every recorded amount since the last reset.
- `pub var count: u32 = 0;` holds the number of `record` calls since the last reset.
- `pub var last: u32 = undefined;` holds the most recent recorded amount; it is `undefined` until the first `record`
  after a reset.
- `record(amount: u32) u64` adds `amount` to `total`, increments `count`, stores `amount` in `last` and returns the new
  `total`.
- `reset() void` sets `total` and `count` to `0` and `last` to `undefined`.
- `total` never overflows for any sequence of fewer than 2^32 calls.

## Docs

- [Variables](https://ziglang.org/documentation/0.17.1/#Variables)
- [Namespace-Level Variables](https://ziglang.org/documentation/0.17.1/#Namespace-Level-Variables)
- [undefined](https://ziglang.org/documentation/0.17.1/#undefined)
- [Primitive Values](https://ziglang.org/documentation/0.17.1/#Primitive-Values)
- [Type Coercion](https://ziglang.org/documentation/0.17.1/#Type-Coercion)

## Done When

- `zig build test -Dmodule=01 -Dtask=02` passes.
