# T02: Field Access

## Description

Read, write and aggregate struct fields selected by compile-time names.

## Requirements

- `pub const Stats = struct { name: []const u8 = "", level: u16 = 1, strength: u8 = 0, agility: u8 = 0, intellect: u8 = 0 };`
- `get(stats: Stats, comptime name: []const u8) u16` returns the integer field called `name`.
- `set(stats: *Stats, comptime name: []const u8, value: u16) void` stores `value` in the integer field called `name`. Callers guarantee `value` fits in the field type.
- `boost(stats: *Stats, comptime name: []const u8, amount: u8) void` adds `amount` to the integer field called `name`, clamped to the largest value of the field type.
- `sumIntFields(value: anytype) i64` returns the sum of every integer field of the struct `value`; fields of other types are ignored. Callers guarantee the sum fits in `i64`.
- `highestStat(stats: Stats) []const u8` returns the name of the `u8` field of `stats` with the largest value; ties go to the field declared first.

## Docs

- [@field](https://ziglang.org/documentation/0.17.1/#field)
- [@typeInfo](https://ziglang.org/documentation/0.17.1/#typeInfo)
- [@TypeOf](https://ziglang.org/documentation/0.17.1/#TypeOf)
- [inline for](https://ziglang.org/documentation/0.17.1/#inline-for)
- [std.lang.Type.Struct](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Struct)

## Done When

- `zig build test -Dmodule=09 -Dtask=02` passes.
