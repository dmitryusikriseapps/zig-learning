/// Errors returned by `dispatch`.
pub const DispatchError = error{ UnknownCommand, WrongArgumentCount, InvalidArgument };

/// Returns the number of public functions declared in `Commands`.
pub fn commandCount(comptime Commands: type) usize {
    _ = Commands;
    @panic("TODO");
}

/// Returns the number of parameters of the command `name`, or `null` when there is no such command.
pub fn arity(comptime Commands: type, name: []const u8) ?usize {
    _ = Commands;
    _ = name;
    @panic("TODO");
}

/// Calls the command named `args[0]` with the remaining arguments and returns its result as `i64`.
pub fn dispatch(comptime Commands: type, args: []const []const u8) DispatchError!i64 {
    _ = Commands;
    _ = args;
    @panic("TODO");
}
