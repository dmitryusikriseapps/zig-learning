# T03: Struct Flags

## Description

Parse command-line flags into any struct, deriving each flag's name, type and default value from the struct definition.

## Requirements

- `ParseError = error{ UnknownFlag, MissingValue, InvalidValue, MissingFlag, UnexpectedArgument }`.
- `parse(comptime Flags: type, args: []const []const u8) ParseError!Flags` returns a `Flags` value built from `args`, which excludes the program name.
- `Flags` is a struct whose fields are `bool`, integer types, `[]const u8` or enum types; any other field type is a compile error made with `@compileError`.
- Every field is a flag named `--` followed by the field name with each `_` replaced by `-`, so `dry_run` is `--dry-run`.
- Fields start with their default values. A field without a default value is required: `error.MissingFlag` is returned when no argument sets it.
- A `bool` field is set to `true` by `--<name>` and to `false` by `--no-<name>`; a value given with `=` returns `error.InvalidValue`.
- Every other field takes a value as `--<name>=<value>` or `--<name> <value>`; in the second form the next argument is always the value. `--<name>` as the last argument returns `error.MissingValue`.
- Integer values are decimal and must fit the field type; enum values are tag names; `[]const u8` values are used unchanged and may be empty. Any other value returns `error.InvalidValue`.
- Later arguments override earlier ones.
- An argument that does not start with `--` returns `error.UnexpectedArgument`; a flag that matches no field, including `--no-<name>` for a field that is not `bool`, returns `error.UnknownFlag`.
- Errors are returned for the first invalid argument, before required fields are checked.
- Nothing is allocated; string fields point into `args` or into default values.

## Docs

- [@typeInfo](https://ziglang.org/documentation/0.17.1/#typeInfo)
- [@field](https://ziglang.org/documentation/0.17.1/#field)
- [Default Field Values](https://ziglang.org/documentation/0.17.1/#Default-Field-Values)
- [inline for](https://ziglang.org/documentation/0.17.1/#inline-for)
- [@compileError](https://ziglang.org/documentation/0.17.1/#compileError)
- [std.lang.Type.Struct](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Struct)
- [std.lang.Type.Struct.FieldAttributes.defaultValue](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Struct.FieldAttributes.defaultValue)
- [std.fmt.parseInt](https://ziglang.org/documentation/0.17.1/std/#std.fmt.parseInt)
- [std.meta.stringToEnum](https://ziglang.org/documentation/0.17.1/std/#std.meta.stringToEnum)

## Done When

- `zig build test -Dmodule=11 -Dtask=03` passes.
