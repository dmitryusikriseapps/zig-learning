const std = @import("std");
const solution = @import("solution.zig");

const Priority = enum { low, normal, high };

const Command = union(enum) {
    add: struct { title: []const u8, priority: Priority = .normal },
    done: struct { id: u32 },
    list: void,
    move_to: struct { id: u32, list: []const u8, keep_copy: bool = false },
    shift: struct { by: i8 = 1 },
};

test "parseCommand fills required and default fields" {
    const add = try solution.parseCommand(Command, &.{ "add", "buy milk" });
    try std.testing.expectEqualStrings("buy milk", add.add.title);
    try std.testing.expectEqual(Priority.normal, add.add.priority);
    const urgent = try solution.parseCommand(Command, &.{ "add", "", "high" });
    try std.testing.expectEqualStrings("", urgent.add.title);
    try std.testing.expectEqual(Priority.high, urgent.add.priority);
}

test "parseCommand reads integers and booleans" {
    const done = try solution.parseCommand(Command, &.{ "done", "42" });
    try std.testing.expectEqual(@as(u32, 42), done.done.id);
    const move = try solution.parseCommand(Command, &.{ "move-to", "7", "archive", "true" });
    try std.testing.expectEqual(@as(u32, 7), move.move_to.id);
    try std.testing.expectEqualStrings("archive", move.move_to.list);
    try std.testing.expectEqual(true, move.move_to.keep_copy);
    const plain = try solution.parseCommand(Command, &.{ "move-to", "8", "inbox" });
    try std.testing.expectEqual(false, plain.move_to.keep_copy);
    const back = try solution.parseCommand(Command, &.{ "shift", "-3" });
    try std.testing.expectEqual(@as(i8, -3), back.shift.by);
    const default = try solution.parseCommand(Command, &.{"shift"});
    try std.testing.expectEqual(@as(i8, 1), default.shift.by);
}

test "parseCommand selects void subcommands" {
    const list = try solution.parseCommand(Command, &.{"list"});
    try std.testing.expect(list == .list);
    try std.testing.expectError(error.TooManyArguments, solution.parseCommand(Command, &.{ "list", "all" }));
}

test "parseCommand rejects missing and unknown subcommands" {
    try std.testing.expectError(error.MissingCommand, solution.parseCommand(Command, &.{}));
    try std.testing.expectError(error.UnknownCommand, solution.parseCommand(Command, &.{"remove"}));
    try std.testing.expectError(error.UnknownCommand, solution.parseCommand(Command, &.{"move_to"}));
    try std.testing.expectError(error.UnknownCommand, solution.parseCommand(Command, &.{"Add"}));
    try std.testing.expectError(error.UnknownCommand, solution.parseCommand(Command, &.{""}));
}

test "parseCommand rejects missing and extra arguments" {
    try std.testing.expectError(error.MissingArgument, solution.parseCommand(Command, &.{"add"}));
    try std.testing.expectError(error.MissingArgument, solution.parseCommand(Command, &.{ "move-to", "1" }));
    try std.testing.expectError(error.TooManyArguments, solution.parseCommand(Command, &.{ "done", "1", "2" }));
    try std.testing.expectError(error.TooManyArguments, solution.parseCommand(Command, &.{ "add", "a", "low", "x" }));
}

test "parseCommand rejects invalid values" {
    try std.testing.expectError(error.InvalidValue, solution.parseCommand(Command, &.{ "done", "-1" }));
    try std.testing.expectError(error.InvalidValue, solution.parseCommand(Command, &.{ "done", "one" }));
    try std.testing.expectError(error.InvalidValue, solution.parseCommand(Command, &.{ "add", "x", "urgent" }));
    try std.testing.expectError(error.InvalidValue, solution.parseCommand(Command, &.{ "move-to", "1", "a", "yes" }));
    try std.testing.expectError(error.InvalidValue, solution.parseCommand(Command, &.{ "shift", "128" }));
}

test "writeCommands lists every subcommand" {
    var aw: std.Io.Writer.Allocating = .init(std.testing.allocator);
    defer aw.deinit();
    try solution.writeCommands(Command, &aw.writer);
    try std.testing.expectEqualStrings(
        \\add <title> [<priority>]
        \\done <id>
        \\list
        \\move-to <id> <list> [<keep-copy>]
        \\shift [<by>]
        \\
    , aw.written());
}

test "writeCommands fails when the writer is full" {
    var buffer: [10]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try std.testing.expectError(error.WriteFailed, solution.writeCommands(Command, &w));
}
