const std = @import("std");

/// Returns `parts` joined with `separator`, built at compile time.
pub fn join(comptime parts: []const []const u8, comptime separator: []const u8) []const u8 {
    _ = parts;
    _ = separator;
    @panic("TODO");
}

/// Returns the camelCase form of the snake_case `name`, built at compile time.
pub fn snakeToCamel(comptime name: []const u8) []const u8 {
    _ = name;
    @panic("TODO");
}

/// Returns `coefficients[0] + coefficients[1] * x + coefficients[2] * x * x + ...`.
pub fn polynomial(coefficients: anytype, x: i64) i64 {
    _ = coefficients;
    _ = x;
    @panic("TODO");
}

/// Command of a small interactive shell.
pub const Command = enum { help, list, add, remove, quit };

/// Maps every command name and alias to its command.
pub const commands: std.StaticStringMap(Command) = .initComptime(.{}); // TODO: add the names.

/// Returns the command named `name`, or `null` when there is none.
pub fn parseCommand(name: []const u8) ?Command {
    _ = name;
    @panic("TODO");
}

/// Reserved words recognized by `isKeyword`.
pub const keyword_list = [_][]const u8{
    "const",
    "var",
    "fn",
    "pub",
    "return",
    "if",
    "else",
    "while",
    "for",
    "switch",
    "comptime",
    "inline",
};

/// Contains every word of `keyword_list`.
pub const keywords: std.StaticStringMap(void) = .initComptime(.{}); // TODO: from `keyword_list`.

/// Returns whether `word` is in `keyword_list`.
pub fn isKeyword(word: []const u8) bool {
    _ = word;
    @panic("TODO");
}
