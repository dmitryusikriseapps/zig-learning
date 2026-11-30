# T04: Struct Dump

## Description

Write any struct as `name=value` pairs into a caller-provided buffer by walking its fields.

## Requirements

- `pub const DumpError = error{NoSpaceLeft};`
- `fieldNameAt(comptime T: type, index: usize) ?[]const u8` returns the name of field number `index` of the struct `T` in declaration order, or `null` when `index` is out of range.
- `dump(value: anytype, buffer: []u8) DumpError![]u8` writes every field of the struct `value` in declaration order as `name=value`, separated by single spaces, into `buffer` and returns the written part of `buffer`.
- Integers are written in decimal, with a leading `-` for negative values.
- `bool` values are written as `true` or `false`.
- `[]const u8` values are written unchanged.
- Enum values are written as their tag name.
- Optional values are written as `null` or as their payload.
- A struct without fields produces an empty slice.
- Returns `error.NoSpaceLeft` when the output does not fit in `buffer`.
- Does not use `std.fmt`.

## Docs

- [@typeInfo](https://ziglang.org/documentation/0.17.1/#typeInfo)
- [@field](https://ziglang.org/documentation/0.17.1/#field)
- [@tagName](https://ziglang.org/documentation/0.17.1/#tagName)
- [inline for](https://ziglang.org/documentation/0.17.1/#inline-for)
- [Inline Switch Prongs](https://ziglang.org/documentation/0.17.1/#Inline-Switch-Prongs)
- [std.lang.Type.Struct](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Struct)

## Done When

- `zig build test -Dmodule=09 -Dtask=04` passes.
