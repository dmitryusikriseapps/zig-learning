# T12: Sorted Set

## Description

Implement a fixed-capacity sorted set that is generic over the element type, the capacity and the
ordering function.

## Requirements

- `SortedSet(comptime T: type, comptime capacity: usize, comptime lessThan: fn (a: T, b: T) bool) type`
  returns a struct with fields `buffer: [capacity]T = undefined` and `len: usize = 0`, so `.{}` is
  an empty set. `capacity == 0` is a compile error.
- Two values are equal when neither is `lessThan` the other. Items are kept in ascending `lessThan`
  order without duplicates.
- `Error` is `error{SetFull}`.
- `insert(self: *Self, value: T) Error!bool` adds `value` and returns `true`; returns `false`
  without changes when an equal value is present, even when the set is full; returns `error.SetFull`
  when the set holds `capacity` items and `value` is new.
- `insertAll(self: *Self, values: anytype) Error!usize` inserts every element of a tuple or array in
  order and returns how many were new; on `error.SetFull` the elements before the failing one stay
  inserted.
- `contains(self: *const Self, value: T) bool` returns whether an equal value is present, using
  binary search.
- `remove(self: *Self, value: T) bool` removes an equal value and returns whether one was present.
- `min(self: *const Self) ?T` and `max(self: *const Self) ?T` return the first and last items, or
  `null` when empty.
- `items(self: *const Self) []const T` returns the items in order.

## Docs

- [Generic Data Structures](https://ziglang.org/documentation/0.17.1/#Generic-Data-Structures)
- [Compile-Time Parameters](https://ziglang.org/documentation/0.17.1/#Compile-Time-Parameters)
- [Function Parameter Type Inference](https://ziglang.org/documentation/0.17.1/#Function-Parameter-Type-Inference)
- [inline for](https://ziglang.org/documentation/0.17.1/#inline-for)
- [@compileError](https://ziglang.org/documentation/0.17.1/#compileError)
- [Functions](https://ziglang.org/documentation/0.17.1/#Functions)
- [std.mem.lessThan](https://ziglang.org/documentation/0.17.1/std/#std.mem.lessThan)

## Done When

- `zig build test -Dmodule=08 -Dtask=12` passes.
