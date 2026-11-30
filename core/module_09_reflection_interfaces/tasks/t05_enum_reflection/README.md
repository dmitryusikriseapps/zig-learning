# T05: Enum Reflection

## Description

Inspect, parse and step through enum tags generically.

## Requirements

- `tagCount(comptime E: type) usize` returns the number of named tags of the enum `E`.
- `nameOf(value: anytype) []const u8` returns the tag name of the enum value `value`.
- `parse(comptime E: type, name: []const u8) ?E` returns the tag of `E` called exactly `name`, or `null`.
- `next(value: anytype) @TypeOf(value)` returns the tag declared after `value` in the exhaustive enum of `value`; the last tag is followed by the first.
- `maxBacking(comptime E: type) i64` returns the largest backing integer among the named tags of `E`.
- `nameOrNull(value: anytype) ?[]const u8` returns the tag name of `value`, or `null` when `value` is an unnamed value of a non-exhaustive enum.
- `fromBacking(comptime E: type, value: i64) ?E` returns the value of `E` whose backing integer is `value`, or `null` when no such value exists. Every integer of the backing type exists in a non-exhaustive enum.

## Docs

- [enum](https://ziglang.org/documentation/0.17.1/#enum)
- [Non-exhaustive enum](https://ziglang.org/documentation/0.17.1/#Non-exhaustive-enum)
- [@typeInfo](https://ziglang.org/documentation/0.17.1/#typeInfo)
- [@tagName](https://ziglang.org/documentation/0.17.1/#tagName)
- [@backingInt](https://ziglang.org/documentation/0.17.1/#backingInt)
- [std.lang.Type.Enum](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Enum)
- [std.meta.stringToEnum](https://ziglang.org/documentation/0.17.1/std/#std.meta.stringToEnum)
- [std.enums.values](https://ziglang.org/documentation/0.17.1/std/#std.enums.values)
- [std.enums.tagName](https://ziglang.org/documentation/0.17.1/std/#std.enums.tagName)
- [std.enums.fromInt](https://ziglang.org/documentation/0.17.1/std/#std.enums.fromInt)

## Done When

- `zig build test -Dmodule=09 -Dtask=05` passes.
