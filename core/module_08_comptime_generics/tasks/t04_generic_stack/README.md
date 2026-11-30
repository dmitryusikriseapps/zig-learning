# T04: Generic Stack

## Description

Implement a fixed-capacity stack whose element type and capacity are compile-time parameters.

## Requirements

- `Stack(comptime T: type, comptime capacity: usize) type` returns a struct with fields `items: [capacity]T = undefined` and `len: usize = 0`, so `.{}` is an empty stack.
- `Error` is `error{StackFull}`.
- `push(self: *Self, item: T) Error!void` adds `item` on top; returns `error.StackFull` and leaves the stack unchanged when it holds `capacity` items.
- `pop(self: *Self) ?T` removes and returns the top item, or `null` when empty.
- `peek(self: *const Self) ?T` returns the top item without removing it, or `null` when empty.
- `isEmpty(self: *const Self) bool` and `isFull(self: *const Self) bool` report the fill state.
- `slice(self: *const Self) []const T` returns the items from bottom to top.
- `clear(self: *Self) void` removes every item.
- A stack with `capacity == 0` is always empty and full.

## Docs

- [Generic Data Structures](https://ziglang.org/documentation/0.17.1/#Generic-Data-Structures)
- [Compile-Time Parameters](https://ziglang.org/documentation/0.17.1/#Compile-Time-Parameters)
- [@This](https://ziglang.org/documentation/0.17.1/#This)
- [Default Field Values](https://ziglang.org/documentation/0.17.1/#Default-Field-Values)
- [Errors](https://ziglang.org/documentation/0.17.1/#Errors)
- [Slices](https://ziglang.org/documentation/0.17.1/#Slices)

## Done When

- `zig build test -Dmodule=08 -Dtask=04` passes.
