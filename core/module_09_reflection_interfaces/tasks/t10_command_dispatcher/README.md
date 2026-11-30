# T10: Command Dispatcher

## Description

Call the public functions of any struct by name, converting string arguments to the parameter types found through function reflection.

## Requirements

- `pub const DispatchError = error{ UnknownCommand, WrongArgumentCount, InvalidArgument };`
- A command is a public function declared in `Commands`; other declarations and private functions are not commands.
- Commands take parameters of integer types, `bool` or `[]const u8`, and return `void`, `bool` or an integer type whose values fit in `i64`.
- `commandCount(comptime Commands: type) usize` returns the number of commands in `Commands`.
- `arity(comptime Commands: type, name: []const u8) ?usize` returns the number of parameters of the command `name`, or `null` when there is no such command.
- `dispatch(comptime Commands: type, args: []const []const u8) DispatchError!i64` calls the command named `args[0]` with the remaining arguments and returns its result: `0` for `void`, `1` or `0` for `bool`, the value itself for integers.
- Integer arguments are decimal with an optional leading `-` and must fit the parameter type; `bool` arguments are exactly `true` or `false`; `[]const u8` arguments are passed unchanged.
- Returns `error.UnknownCommand` when `args` is empty or `args[0]` is not a command.
- Returns `error.WrongArgumentCount` when the number of remaining arguments differs from the command's parameter count.
- Returns `error.InvalidArgument` when an argument cannot be converted to its parameter type.
- Does not use `std.fmt`.

## Docs

- [Function Reflection](https://ziglang.org/documentation/0.17.1/#Function-Reflection)
- [@typeInfo](https://ziglang.org/documentation/0.17.1/#typeInfo)
- [@field](https://ziglang.org/documentation/0.17.1/#field)
- [@call](https://ziglang.org/documentation/0.17.1/#call)
- [inline for](https://ziglang.org/documentation/0.17.1/#inline-for)
- [Tuples](https://ziglang.org/documentation/0.17.1/#Tuples)
- [std.lang.Type.Fn](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Fn)
- [std.lang.Type.Struct](https://ziglang.org/documentation/0.17.1/std/#std.lang.Type.Struct)
- [std.meta.ArgsTuple](https://ziglang.org/documentation/0.17.1/std/#std.meta.ArgsTuple)
- [std.mem.eql](https://ziglang.org/documentation/0.17.1/std/#std.mem.eql)

## Done When

- `zig build test -Dmodule=09 -Dtask=10` passes.
