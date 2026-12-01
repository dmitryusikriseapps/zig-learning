# T09: Type Construction

## Description

Build integer, struct, enum, union and tuple types at compile time with `@Int`, `@Struct`, `@Enum`, `@Union` and `@Tuple`, and use them at runtime.

## Requirements

- `signExtend(comptime bits: u16, raw: u64) i64` returns the lowest `bits` bits of `raw` read as a signed two's complement integer. It truncates to `@Int(.unsigned, bits)` and reinterprets as `@Int(.signed, bits)`. `bits` is `1` to `64`.
- `fitsIn(comptime signedness: std.lang.Signedness, comptime bits: u16, value: i128) bool` returns whether `value` can be stored in `@Int(signedness, bits)`. `bits` is `0` to `128`.
- `packedSize(comptime widths: []const u16) usize` returns `@sizeOf` a packed struct built with `@Struct`. The struct has one unsigned integer field per entry of `widths`, in order, named `"0"`, `"1"` and so on. Callers guarantee at least one width and a total of at most `64` bits.
- `pack(comptime widths: []const u16, values: [widths.len]u64) error{ValueTooWide}!u64` stores `values[i]` in field `i` of the same packed struct and returns its bits, so the first field is in the lowest bits. A value that does not fit its field's width returns `error.ValueTooWide`.
- `unpack(comptime widths: []const u16, word: u64) [widths.len]u64` reads the low bits of `word` as the same packed struct and returns its fields. Bits above the total width are ignored.
- `tagValue(comptime names: []const []const u8, comptime values: []const u16, name: []const u8) ?u16` builds an exhaustive enum with `@Enum` whose tag `names[i]` has the value `values[i]`. It returns the value of the tag called `name`, or `null` when there is none. Callers guarantee at least one name, `values.len >= names.len`, and that names and values are unique; extra values are ignored.
- `reinterpret(comptime T: type, comptime U: type, value: T) U` builds an extern union with `@Union` that has the fields `from: T` and `to: U`. It writes `value` to `from` and returns `to`. Callers guarantee `@sizeOf(T) == @sizeOf(U)` and that both types are allowed in an extern union.
- `splitAt(comptime T: type, items: []const T, index: usize) @Tuple(&.{ []const T, []const T })` returns `items[0..index]` and `items[index..]`, with `index` limited to `items.len`.

## Docs

- [@Int](https://ziglang.org/documentation/0.17.1/#Int)
- [@Struct](https://ziglang.org/documentation/0.17.1/#Struct)
- [@Enum](https://ziglang.org/documentation/0.17.1/#Enum)
- [@Union](https://ziglang.org/documentation/0.17.1/#Union)
- [@Tuple](https://ziglang.org/documentation/0.17.1/#Tuple)
- [packed struct](https://ziglang.org/documentation/0.17.1/#packed-struct)
- [extern union](https://ziglang.org/documentation/0.17.1/#extern-union)
- [@field](https://ziglang.org/documentation/0.17.1/#field)
- [Destructuring Tuples](https://ziglang.org/documentation/0.17.1/#Destructuring-Tuples)
- [std.lang.Type.Struct.FieldAttributes](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Struct.FieldAttributes)
- [std.lang.Type.Union.FieldAttributes](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Union.FieldAttributes)
- [std.lang.Type.Enum.Mode](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Enum.Mode)
- [std.fmt.comptimePrint](https://ziglang.org/documentation/0.17.1/std/#std.fmt.comptimePrint)
- [std.math.cast](https://ziglang.org/documentation/0.17.1/std/#std.math.cast)
- [std.meta.stringToEnum](https://ziglang.org/documentation/0.17.1/std/#std.meta.stringToEnum)

## Done When

- `zig build test -Dmodule=14 -Dtask=09` passes.
