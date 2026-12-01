# T04: Help Text

## Description

Generate the `--help` text of a program from the struct that defines its flags, including types, defaults and descriptions declared next to the fields.

## Requirements

- `Flags` follows the rules of T03: fields of `bool`, integer types, `[]const u8` or enum types, flag names with `_` replaced by `-`, and fields without default values are required; any other field type is a compile error made with `@compileError`.
- The spec of a field is `--<name>` for `bool`, `--<name> <int>` for integers, `--<name> <string>` for `[]const u8` and `--<name> <tags>` for enums, where `<tags>` is the tag names in declaration order separated by `|` inside `<` and `>`.
- The description of a field is the string in the field of the same name of the declaration `pub const help` in `Flags`; it is empty when `Flags` has no `help` declaration or `help` has no such field.
- `writeHelp(comptime Flags: type, w: *std.Io.Writer, program: []const u8) std.Io.Writer.Error!void` writes:
  - `usage: <program>`, then ` <spec>` for each required field in declaration order, then ` [options]\n`.
  - `\noptions:\n`.
  - One line per field in declaration order: two spaces, the spec padded with spaces to 20 bytes (longer specs are not cut), one space, the description followed by one space when it is not empty, then `(required)` or `(default: <value>)`, then `\n`.
  - Default values are written as `true` or `false` for `bool`, in decimal for integers, inside double quotes for `[]const u8` and as the tag name for enums.
  - A last line for `--help` in the same layout with the description `Show this help` and nothing after it.
- Returns `error.WriteFailed` when `w` fails.

## Docs

- [@typeInfo](https://ziglang.org/documentation/0.17.1/#typeInfo)
- [@hasDecl](https://ziglang.org/documentation/0.17.1/#hasDecl)
- [@hasField](https://ziglang.org/documentation/0.17.1/#hasField)
- [@field](https://ziglang.org/documentation/0.17.1/#field)
- [Default Field Values](https://ziglang.org/documentation/0.17.1/#Default-Field-Values)
- [Anonymous Struct Literals](https://ziglang.org/documentation/0.17.1/#Anonymous-Struct-Literals)
- [comptime](https://ziglang.org/documentation/0.17.1/#comptime)
- [std.lang.Type.Struct.FieldAttributes](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Struct.FieldAttributes)
- [std.lang.Type.Enum](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Enum)
- [std.Io.Writer.print](https://ziglang.org/documentation/0.17.1/std/#std.Io.Writer.print)
- [std.fmt](https://ziglang.org/documentation/0.17.1/std/#std.fmt)

## Done When

- `zig build test -Dmodule=11 -Dtask=04` passes.
