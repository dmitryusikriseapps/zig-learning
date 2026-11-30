# T01: Type Info

## Description

Describe integer, float, pointer, array, optional and struct types with `@typeInfo`.

## Requirements

- `pub const Kind = enum { int, float, pointer, array, optional, @"struct", other };`
- `kindOf(comptime T: type) Kind` returns the `Kind` matching the `@typeInfo` tag of `T`, or `.other` for any other tag.
- `bitsOf(comptime T: type) u16` returns the bit count of an integer or float type, or `0` for any other type.
- `isSigned(comptime T: type) bool` returns `true` for signed integers and every float type, `false` otherwise.
- `arrayLen(comptime T: type) usize` returns the length of an array type, excluding any sentinel, or `0` for any other type.
- `childSize(comptime T: type) usize` returns `@sizeOf` the child type of a pointer, array or optional type, or `0` for any other type.
- `isConstPointer(comptime T: type) bool` returns whether `T` is a pointer or slice type to `const` data.
- `fieldCount(comptime T: type) usize` returns the number of fields of a struct type, or `0` for any other type.

## Docs

- [@typeInfo](https://ziglang.org/documentation/0.17.1/#typeInfo)
- [Builtin Functions](https://ziglang.org/documentation/0.17.1/#Builtin-Functions)
- [Pointers](https://ziglang.org/documentation/0.17.1/#Pointers)
- [@sizeOf](https://ziglang.org/documentation/0.17.1/#sizeOf)
- [std.lang.Type](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type)
- [std.lang.Type.Int](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Int)
- [std.lang.Type.Pointer](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Pointer)
- [std.lang.Type.Struct](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Struct)

## Done When

- `zig build test -Dmodule=09 -Dtask=01` passes.
