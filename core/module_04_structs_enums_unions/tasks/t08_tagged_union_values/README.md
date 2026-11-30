# T08: Tagged Union Values

## Description

Model a dynamically typed value as a tagged union and change its payload and active tag in place.

## Requirements

- `Value` is `union(enum)` with the fields `none: void`, `boolean: bool`, `integer: i64` and `number: f64`.
- `isTruthy(self: Value) bool` returns `false` for `none`, `false`, integer `0`, number `0` or `-0` and NaN; `true` otherwise.
- `negate(self: *Value) void` flips a boolean, negates an integer with wrapping and negates a number; `none` stays unchanged.
- `increment(self: *Value) error{ NotNumeric, Overflow }!void` adds `1` to an integer or a number in place.
- `increment` returns `error.Overflow` for the largest `i64` and `error.NotNumeric` for `none` and booleans, leaving `self` unchanged.
- `promote(self: *Value) void` turns a boolean into the integer `1` or `0` and an integer into the number with the same value; `none` and numbers stay unchanged.
- `eql(self: Value, other: Value) bool` returns whether both have the same active tag and equal payloads; NaN is never equal.
- `sumNumeric(values: []const Value) f64` returns the sum of all integers and numbers, ignoring other values.

## Docs

- [Tagged union](https://ziglang.org/documentation/0.17.1/#Tagged-union)
- [switch](https://ziglang.org/documentation/0.17.1/#switch)
- [Anonymous Union Literals](https://ziglang.org/documentation/0.17.1/#Anonymous-Union-Literals)
- [Errors](https://ziglang.org/documentation/0.17.1/#Errors)
- [Builtin Overflow Functions](https://ziglang.org/documentation/0.17.1/#Builtin-Overflow-Functions)
- [@floatFromInt](https://ziglang.org/documentation/0.17.1/#floatFromInt)

## Done When

- `zig build test -Dmodule=04 -Dtask=08` passes.
