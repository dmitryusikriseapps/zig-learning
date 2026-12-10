# T11: Comptime State

## Description

Build strings, unrolled loops and string maps with mutable compile-time variables.

## Requirements

- `join(comptime parts: []const []const u8, comptime separator: []const u8) []const u8` returns
  `parts` joined with `separator` between neighbors; no parts returns `""`.
- `snakeToCamel(comptime name: []const u8) []const u8` returns the camelCase form of `name`: every
  `_` is dropped and the character after it is upper-cased, so `"max_line_len"` becomes
  `"maxLineLen"`. Callers guarantee `name` is non-empty, lower case, and has no leading, trailing or
  repeated `_`.
- `join` and `snakeToCamel` build their result in a `comptime` block that updates a `var` with `++`.
  A `comptime` block cannot `return` from a function called at runtime, so `break` out of a labeled
  one instead.
- `polynomial(coefficients: anytype, x: i64) i64` returns `c0 + c1 * x + c2 * x * x + ...` for a
  tuple of integer coefficients listed lowest degree first. Elements may have different integer
  types that coerce to `i64`; an empty tuple returns `0`. Callers guarantee no overflow.
- `polynomial` uses Horner's method from the highest coefficient down, with an `inline while` and a
  `comptime var` index, since tuple elements need comptime-known indices.
- `Command` is `enum { help, list, add, remove, quit }`.
- `commands` is a `std.StaticStringMap(Command)` built with `initComptime` that maps exactly these
  ten names: `help` and `?` to `.help`, `list` and `ls` to `.list`, `add` to `.add`, `remove` and
  `rm` to `.remove`, `quit`, `exit` and `q` to `.quit`.
- `parseCommand(name: []const u8) ?Command` returns the command for `name`, compared
  case-sensitively, or `null` when there is none.
- `keywords` is a `std.StaticStringMap(void)` holding exactly the words of `keyword_list`. Its key
  list, an array of one-element tuples, is generated from `keyword_list` in a `comptime` block
  rather than written out by hand.
- `isKeyword(word: []const u8) bool` returns whether `word` is one of `keywords`.
- The solution contains no `@compileLog`. Use it while working to print comptime values; it always
  fails the build.

## Docs

- [Compile-Time Variables](https://ziglang.org/documentation/0.17.1/#Compile-Time-Variables)
- [Compile-Time Expressions](https://ziglang.org/documentation/0.17.1/#Compile-Time-Expressions)
- [inline while](https://ziglang.org/documentation/0.17.1/#inline-while)
- [Blocks](https://ziglang.org/documentation/0.17.1/#Blocks)
- [Table of Operators](https://ziglang.org/documentation/0.17.1/#Table-of-Operators) (`++`)
- [Tuples](https://ziglang.org/documentation/0.17.1/#Tuples)
- [@compileLog](https://ziglang.org/documentation/0.17.1/#compileLog)
- [std.StaticStringMap](https://ziglang.org/documentation/0.17.1/std/#std.StaticStringMap)
- [std.static_string_map.StaticStringMapWithEql.initComptime](https://ziglang.org/documentation/0.17.1/std/#std.static_string_map.StaticStringMapWithEql.initComptime)
- [std.ascii.toUpper](https://ziglang.org/documentation/0.17.1/std/#std.ascii.toUpper)

## Done When

- `zig build test -Dmodule=08 -Dtask=11` passes.
