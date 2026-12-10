# T09: Type Construction

## Description

Build integer, struct, enum, union, tuple, pointer and function types at compile time with `@Int`,
`@Struct`, `@Enum`, `@Union`, `@Tuple`, `@Pointer` and `@Fn`, and use them at runtime.

## Requirements

- `signExtend(comptime bits: u16, raw: u64) i64` returns the lowest `bits` bits of `raw` read as a
  signed two's complement integer. It truncates to `@Int(.unsigned, bits)` and reinterprets as
  `@Int(.signed, bits)`. `bits` is `1` to `64`.
- `fitsIn(comptime signedness: std.lang.Signedness, comptime bits: u16, value: i128) bool` returns
  whether `value` can be stored in `@Int(signedness, bits)`. `bits` is `0` to `128`.
- `packedSize(comptime widths: []const u16) usize` returns `@sizeOf` a packed struct built with
  `@Struct`. The struct has one unsigned integer field per entry of `widths`, in order, named `"0"`,
  `"1"` and so on. Callers guarantee at least one width and a total of at most `64` bits.
- `pack(comptime widths: []const u16, values: [widths.len]u64) error{ValueTooWide}!u64` stores
  `values[i]` in field `i` of the same packed struct and returns its bits, so the first field is in
  the lowest bits. A value that does not fit its field's width returns `error.ValueTooWide`.
- `unpack(comptime widths: []const u16, word: u64) [widths.len]u64` reads the low bits of `word` as
  the same packed struct and returns its fields. Bits above the total width are ignored.
- `tagValue(comptime names: []const []const u8, comptime values: []const u16, name: []const u8) ?u16`
  builds an exhaustive enum with `@Enum` whose tag `names[i]` has the value `values[i]`. It returns
  the value of the tag called `name`, or `null` when there is none. Callers guarantee at least one
  name, `values.len >= names.len`, and that names and values are unique; extra values are ignored.
- `reinterpret(comptime T: type, comptime U: type, value: T) U` builds an extern union with `@Union`
  that has the fields `from: T` and `to: U`. It writes `value` to `from` and returns `to`. Callers
  guarantee `@sizeOf(T) == @sizeOf(U)` and that both types are allowed in an extern union.
- `splitAt(comptime T: type, items: []const T, index: usize) @Tuple(&.{ []const T, []const T })`
  returns `items[0..index]` and `items[index..]`, with `index` limited to `items.len`.
- `pointerTypeName(comptime size: std.lang.Type.Pointer.Size, comptime T: type, comptime is_const: bool, comptime alignment: ?usize, comptime sentinel: ?T) []const u8`
  returns `@typeName` of the pointer type built with `@Pointer` from `size`, the element type `T`,
  `is_const`, `alignment` and `sentinel`. A `null` `alignment` leaves the alignment unspecified, and
  a `null` `sentinel` means no sentinel. An explicit alignment is part of the type even when it
  equals `@alignOf(T)`: `*align(4) u32` is a different type from `*u32`. Callers guarantee a
  sentinel only for `.many` and `.slice`.
- `readUnaligned(comptime T: type, bytes: []const u8, offset: usize) T` returns the `T` stored in
  native byte order at `bytes[offset..][0..@sizeOf(T)]`. It reads through a `*align(1) const T`
  built with `@Pointer`, so `offset` need not be a multiple of `@alignOf(T)`. Callers guarantee
  `offset + @sizeOf(T) <= bytes.len`.
- `callTable(comptime T: type, comptime arity: usize, comptime funcs: anytype, index: usize, args: [arity]T) ?T`
  calls one function of the tuple `funcs`, chosen by the runtime `index`:
  - It builds with `@Fn` the function type that takes `arity` parameters of type `T` and returns
    `T`, and stores every function of `funcs`, in order, in an array of pointers to that type.
  - It calls the pointer at `index` with the elements of `args` as arguments, in order, and returns
    its result.
  - It returns `null` when `index >= funcs.len`. `funcs` may be empty; callers guarantee that every
    function in it has the type above.

## Docs

- [@Int](https://ziglang.org/documentation/0.17.1/#Int)
- [@Struct](https://ziglang.org/documentation/0.17.1/#Struct)
- [@Enum](https://ziglang.org/documentation/0.17.1/#Enum)
- [@Union](https://ziglang.org/documentation/0.17.1/#Union)
- [@Tuple](https://ziglang.org/documentation/0.17.1/#Tuple)
- [@Pointer](https://ziglang.org/documentation/0.17.1/#Pointer)
- [@Fn](https://ziglang.org/documentation/0.17.1/#Fn)
- [packed struct](https://ziglang.org/documentation/0.17.1/#packed-struct)
- [extern union](https://ziglang.org/documentation/0.17.1/#extern-union)
- [@field](https://ziglang.org/documentation/0.17.1/#field)
- [Destructuring Tuples](https://ziglang.org/documentation/0.17.1/#Destructuring-Tuples)
- [Alignment](https://ziglang.org/documentation/0.17.1/#Alignment)
- [@ptrCast](https://ziglang.org/documentation/0.17.1/#ptrCast)
- [@typeName](https://ziglang.org/documentation/0.17.1/#typeName)
- [@call](https://ziglang.org/documentation/0.17.1/#call)
- [std.lang.Type.Struct.FieldAttributes](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Struct.FieldAttributes)
- [std.lang.Type.Union.FieldAttributes](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Union.FieldAttributes)
- [std.lang.Type.Enum.Mode](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Enum.Mode)
- [std.lang.Type.Pointer.Size](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Pointer.Size)
- [std.lang.Type.Pointer.Attributes](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Pointer.Attributes)
- [std.lang.Type.Fn.ParamAttributes](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Fn.ParamAttributes)
- [std.lang.Type.Fn.Attributes](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Fn.Attributes)
- [std.fmt.comptimePrint](https://ziglang.org/documentation/0.17.1/std/#std.fmt.comptimePrint)
- [std.math.cast](https://ziglang.org/documentation/0.17.1/std/#std.math.cast)
- [std.meta.stringToEnum](https://ziglang.org/documentation/0.17.1/std/#std.meta.stringToEnum)

## Done When

- `zig build test -Dmodule=14 -Dtask=09` passes.
