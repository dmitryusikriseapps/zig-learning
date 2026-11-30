# T02: Optional Pointers

## Description

Return pointers into caller-owned slices, or `null` when there is nothing to point to.

## Requirements

- `findFirst(items: []i32, value: i32) ?*i32` returns a pointer to the first element equal to `value`, or `null`.
- `findMax(items: []i32) ?*i32` returns a pointer to the first largest element, or `null` for an empty slice.
- `replaceFirst(items: []i32, old: i32, new: i32) bool` writes `new` into the first element equal to `old` and returns whether one was found.
- `valueOr(ptr: ?*const i32, default: i32) i32` returns the value `ptr` points to, or `default` when `ptr` is `null`.
- `resetIfPresent(ptr: ?*i32) void` sets the value `ptr` points to to `0`; does nothing when `ptr` is `null`.
- Returned pointers point into `items`, so writing through them changes `items`.

## Docs

- [Optional Pointers](https://ziglang.org/documentation/0.17.1/#Optional-Pointers)
- [Optionals](https://ziglang.org/documentation/0.17.1/#Optionals)
- [Pointers](https://ziglang.org/documentation/0.17.1/#Pointers)
- [Slices](https://ziglang.org/documentation/0.17.1/#Slices)
- [for](https://ziglang.org/documentation/0.17.1/#for)

## Done When

- `zig build test -Dmodule=06 -Dtask=02` passes.
