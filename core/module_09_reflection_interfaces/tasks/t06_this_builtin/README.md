# T06: This Builtin

## Description

Build generic and self-referential types whose methods refer to the type through `@This()`.

## Requirements

- `Interval(comptime T: type) type` returns a struct with fields `lo: T` and `hi: T` (`lo <= hi`) and these methods:
  - `init(a: T, b: T) Self` returns the interval between `a` and `b` in either order.
  - `width(self: Self) T` returns `hi - lo`.
  - `contains(self: Self, x: T) bool` returns whether `lo <= x <= hi`.
  - `intersect(self: Self, other: Self) ?Self` returns the overlap of both intervals, or `null` when they do not overlap; intervals sharing one endpoint overlap.
  - `hull(self: Self, other: Self) Self` returns the smallest interval containing both.
- `Chain(comptime T: type) type` returns a struct with fields `value: T` and `next: ?*const Self = null` and these methods:
  - `len(self: *const Self) usize` returns the number of links from `self` to the end of the chain.
  - `last(self: *const Self) T` returns the value of the final link.
  - `find(self: *const Self, value: T) ?*const Self` returns the first link from `self` holding `value`, or `null`.
- `Self` is the type returned by `Interval` or `Chain`.

## Docs

- [@This](https://ziglang.org/documentation/0.17.1/#This)
- [Generic Data Structures](https://ziglang.org/documentation/0.17.1/#Generic-Data-Structures)
- [Optional Pointers](https://ziglang.org/documentation/0.17.1/#Optional-Pointers)
- [@min](https://ziglang.org/documentation/0.17.1/#min)
- [@max](https://ziglang.org/documentation/0.17.1/#max)

## Done When

- `zig build test -Dmodule=09 -Dtask=06` passes.
