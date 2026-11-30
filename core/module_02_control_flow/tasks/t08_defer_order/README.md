# T08: Defer Order

## Description

Record the order in which deferred statements run as decimal digits of a namespace-level trace.

## Requirements

- `pub var trace: u64 = 0;` holds the recorded digits.
- `appendDigit(digit: u4) void` sets `trace` to `trace * 10 + digit`. Callers guarantee `digit <= 9`.
- `resetTrace() void` sets `trace` to `0`.
- `reverseOrder() void` defers `appendDigit(1)`, `appendDigit(2)` and `appendDigit(3)` in that order, then appends `4`; `trace` gains `4321`.
- `scopedDefer() void` appends `1`, then in an inner block defers `appendDigit(2)` and appends `3`, then appends `4` after the block; `trace` gains `1324`.
- `earlyReturn(value: u16) u32` first defers `appendDigit(9)`; it returns `0` when `value` is `0`; otherwise it defers `appendDigit(8)`, appends `1` and returns `value * 2`. `trace` gains `9` for `0` and `189` otherwise.
- `loopDefer(count: u3) void` runs `count` iterations; each iteration defers `appendDigit(1)` and then appends `2`; `trace` gains `21` per iteration.
- `deferReadsLatest() void` declares a local `var digit: u4 = 1`, defers `appendDigit(digit)`, sets `digit` to `7` and appends `3`; `trace` gains `37`.

## Docs

- [defer](https://ziglang.org/documentation/0.17.1/#defer)
- [Blocks](https://ziglang.org/documentation/0.17.1/#Blocks)
- [Namespace-Level Variables](https://ziglang.org/documentation/0.17.1/#Namespace-Level-Variables)
- [for](https://ziglang.org/documentation/0.17.1/#for)

## Done When

- `zig build test -Dmodule=02 -Dtask=08` passes.
