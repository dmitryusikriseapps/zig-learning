# T03: File Struct

## Description

Implement a bounded counter whose type is the source file itself.

## Requirements

- `solution.zig` has the top-level fields `value: u32 = 0` and `limit: u32`.
- `init(limit: u32) Counter` returns a counter with `value` `0` and the given `limit`.
- `increment(self: *Counter) bool` adds `1` to `value` and returns `true`; when `value == limit` it leaves `value` unchanged and returns `false`.
- `add(self: *Counter, amount: u32) u32` adds `amount` to `value`, stopping at `limit`, and returns the part of `amount` that did not fit, without overflowing.
- `remaining(self: Counter) u32` returns `limit - value`.
- `reset(self: *Counter) void` sets `value` to `0`.
- Callers guarantee `value <= limit` for every counter they create.

## Docs

- [Source File Structs](https://ziglang.org/documentation/0.17.1/#Source-File-Structs)
- [struct](https://ziglang.org/documentation/0.17.1/#struct)
- [Default Field Values](https://ziglang.org/documentation/0.17.1/#Default-Field-Values)
- [@This](https://ziglang.org/documentation/0.17.1/#This)
- [@import](https://ziglang.org/documentation/0.17.1/#import)

## Done When

- `zig build test -Dmodule=04 -Dtask=03` passes.
