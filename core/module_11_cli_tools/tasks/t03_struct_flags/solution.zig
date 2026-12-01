const std = @import("std");

/// Errors returned by `parse`.
pub const ParseError = error{ UnknownFlag, MissingValue, InvalidValue, MissingFlag, UnexpectedArgument };

/// Returns a `Flags` value built from the command-line arguments `args`.
pub fn parse(comptime Flags: type, args: []const []const u8) ParseError!Flags {
    _ = args;
    @panic("TODO");
}
