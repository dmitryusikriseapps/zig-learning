# T03: Type Functions

## Description

Write functions that take a type and return a new struct type with methods.

## Requirements

- `Pair(comptime T: type) type` returns a struct with fields `first: T` and `second: T` and methods:
  - `swapped(self) Self` returns a pair with `first` and `second` exchanged.
  - `larger(self) T` returns the larger of the two fields.
  - `eql(self, other: Self) bool` returns whether both fields are equal.
- `Range(comptime T: type) type` returns a struct with fields `start: T` (inclusive) and `end: T` (exclusive) and methods:
  - `len(self) T` returns `end - start`.
  - `contains(self, value: T) bool` returns whether `start <= value < end`.
  - `overlaps(self, other: Self) bool` returns whether the ranges share at least one value; an empty range overlaps nothing.
  - `intersection(self, other: Self) ?Self` returns the shared range, or `null` when the ranges do not overlap.
- `T` is any integer or float type. Callers guarantee `start <= end`.
- Calling a type function twice with the same `T` returns the same type.

## Docs

- [Generic Data Structures](https://ziglang.org/documentation/0.17.1/#Generic-Data-Structures)
- [Compile-Time Parameters](https://ziglang.org/documentation/0.17.1/#Compile-Time-Parameters)
- [struct](https://ziglang.org/documentation/0.17.1/#struct)
- [@This](https://ziglang.org/documentation/0.17.1/#This)
- [Optionals](https://ziglang.org/documentation/0.17.1/#Optionals)

## Done When

- `zig build test -Dmodule=08 -Dtask=03` passes.
