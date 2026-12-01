const std = @import("std");

/// Errors returned by `parseCommand`.
pub const ParseError = error{ MissingCommand, UnknownCommand, MissingArgument, TooManyArguments, InvalidValue };

/// Returns the subcommand named by `args[0]` with its payload filled from the remaining arguments.
pub fn parseCommand(comptime Command: type, args: []const []const u8) ParseError!Command {
    _ = args;
    @panic("TODO");
}

/// Writes one line per subcommand of `Command` with its positional parameters.
pub fn writeCommands(comptime Command: type, w: *std.Io.Writer) std.Io.Writer.Error!void {
    _ = Command;
    _ = w;
    @panic("TODO");
}
