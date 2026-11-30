# T03: Has Decl and Field

## Description

Adapt generic code to the fields and public declarations a type provides.

## Requirements

- `hasFieldNamed(comptime T: type, comptime name: []const u8) bool` returns whether the struct, union or enum `T` has a field called `name`.
- `versionOf(comptime T: type) u32` returns `T.version` when `T` has a public `version` declaration, otherwise `0`. A private `version` declaration counts as missing.
- `describe(value: anytype) []const u8` returns `value.describe()` when the type of `value` has a public `describe` declaration, otherwise `"unknown"`.
- `idOf(value: anytype) ?u64` returns the `id` field of `value` when its type has one, otherwise `value.getId()` when its type has a public `getId` declaration, otherwise `null`.
- `copyCommonFields(dst: anytype, src: anytype) usize` copies every field of the struct `src` into the field with the same name and the same type of the struct pointed to by `dst`, and returns the number of copied fields. Fields with a matching name but a different type are skipped.

## Docs

- [@hasDecl](https://ziglang.org/documentation/0.17.1/#hasDecl)
- [@hasField](https://ziglang.org/documentation/0.17.1/#hasField)
- [@field](https://ziglang.org/documentation/0.17.1/#field)
- [@FieldType](https://ziglang.org/documentation/0.17.1/#FieldType)
- [@TypeOf](https://ziglang.org/documentation/0.17.1/#TypeOf)
- [@typeInfo](https://ziglang.org/documentation/0.17.1/#typeInfo)
- [inline for](https://ziglang.org/documentation/0.17.1/#inline-for)

## Done When

- `zig build test -Dmodule=09 -Dtask=03` passes.
