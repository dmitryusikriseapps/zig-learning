# T05: Subcommands

## Description

Select a subcommand from a tagged union and fill its payload struct from positional arguments, and list the available subcommands.

## Requirements

- `Command` is a tagged union. Each field is a subcommand named after the field with each `_` replaced by `-`, so `move_to` is `move-to`.
- A payload is `void` or a struct whose fields are positional parameters in declaration order, of type `bool`, integer types, `[]const u8` or enum types; any other payload is a compile error made with `@compileError`.
- `ParseError = error{ MissingCommand, UnknownCommand, MissingArgument, TooManyArguments, InvalidValue }`.
- `parseCommand(comptime Command: type, args: []const []const u8) ParseError!Command` returns the subcommand named by `args[0]` with its payload filled from the remaining arguments:
  - The arguments fill the payload fields in order; fields left without an argument get their default values.
  - Returns `error.MissingArgument` when a field without a default value gets no argument, and `error.TooManyArguments` when arguments remain after the last field.
  - `bool` values are exactly `true` or `false`; integer values are decimal and must fit the field type; enum values are tag names; `[]const u8` values are used unchanged. Any other value returns `error.InvalidValue`.
  - Returns `error.MissingCommand` when `args` is empty and `error.UnknownCommand` when `args[0]` names no subcommand.
  - Nothing is allocated.
- `writeCommands(comptime Command: type, w: *std.Io.Writer) std.Io.Writer.Error!void` writes one line per subcommand in declaration order: its name, then for each payload field ` <name>` when it has no default value or ` [<name>]` when it has one, with `_` in field names replaced by `-`, then `\n`. It returns `error.WriteFailed` when `w` fails.

## Docs

- [Tagged union](https://ziglang.org/documentation/0.17.1/#Tagged-union)
- [@typeInfo](https://ziglang.org/documentation/0.17.1/#typeInfo)
- [@unionInit](https://ziglang.org/documentation/0.17.1/#unionInit)
- [@field](https://ziglang.org/documentation/0.17.1/#field)
- [void](https://ziglang.org/documentation/0.17.1/#void)
- [inline for](https://ziglang.org/documentation/0.17.1/#inline-for)
- [std.lang.Type.Union](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Union)
- [std.lang.Type.Struct.FieldAttributes.defaultValue](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Struct.FieldAttributes.defaultValue)
- [std.fmt.parseInt](https://ziglang.org/documentation/0.17.1/std/#std.fmt.parseInt)
- [std.meta.stringToEnum](https://ziglang.org/documentation/0.17.1/std/#std.meta.stringToEnum)

## Done When

- `zig build test -Dmodule=11 -Dtask=05` passes.
