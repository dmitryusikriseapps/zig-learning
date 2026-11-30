const std = @import("std");
const solution = @import("solution.zig");

const Calculator = struct {
    pub const name = "calc";
    pub var pings: u32 = 0;

    pub fn add(a: i32, b: i32) i32 {
        return a + b;
    }

    pub fn negate(x: i64) i64 {
        return -x;
    }

    pub fn isEven(x: u8) bool {
        return x % 2 == 0;
    }

    pub fn len(s: []const u8) usize {
        return s.len;
    }

    pub fn answer() u8 {
        return 42;
    }

    pub fn choose(flag: bool, a: u16, b: u16) u16 {
        return if (flag) a else b;
    }

    pub fn ping() void {
        pings += 1;
    }

    fn hidden() i32 {
        return 1;
    }
};

const Empty = struct {};

test "commandCount counts public functions only" {
    try std.testing.expectEqual(@as(usize, 7), solution.commandCount(Calculator));
    try std.testing.expectEqual(@as(usize, 0), solution.commandCount(Empty));
}

test "arity returns parameter counts" {
    try std.testing.expectEqual(@as(?usize, 2), solution.arity(Calculator, "add"));
    try std.testing.expectEqual(@as(?usize, 0), solution.arity(Calculator, "answer"));
    try std.testing.expectEqual(@as(?usize, 3), solution.arity(Calculator, "choose"));
}

test "arity returns null for non-commands" {
    try std.testing.expectEqual(@as(?usize, null), solution.arity(Calculator, "hidden"));
    try std.testing.expectEqual(@as(?usize, null), solution.arity(Calculator, "name"));
    try std.testing.expectEqual(@as(?usize, null), solution.arity(Calculator, "nope"));
    try std.testing.expectEqual(@as(?usize, null), solution.arity(Empty, "add"));
}

test "dispatch calls integer commands" {
    try std.testing.expectEqual(@as(i64, 42), try solution.dispatch(Calculator, &.{ "add", "2", "40" }));
    try std.testing.expectEqual(@as(i64, 5), try solution.dispatch(Calculator, &.{ "negate", "-5" }));
    try std.testing.expectEqual(@as(i64, 42), try solution.dispatch(Calculator, &.{"answer"}));
}

test "dispatch accepts integer extremes" {
    try std.testing.expectEqual(@as(i64, -2_147_483_648), try solution.dispatch(Calculator, &.{ "add", "-2147483648", "0" }));
    try std.testing.expectEqual(@as(i64, 2_147_483_647), try solution.dispatch(Calculator, &.{ "add", "2147483647", "0" }));
}

test "dispatch converts bool arguments and results" {
    try std.testing.expectEqual(@as(i64, 1), try solution.dispatch(Calculator, &.{ "isEven", "4" }));
    try std.testing.expectEqual(@as(i64, 0), try solution.dispatch(Calculator, &.{ "isEven", "7" }));
    try std.testing.expectEqual(@as(i64, 2), try solution.dispatch(Calculator, &.{ "choose", "false", "1", "2" }));
    try std.testing.expectEqual(@as(i64, 1), try solution.dispatch(Calculator, &.{ "choose", "true", "1", "2" }));
}

test "dispatch passes string arguments unchanged" {
    try std.testing.expectEqual(@as(i64, 5), try solution.dispatch(Calculator, &.{ "len", "hello" }));
    try std.testing.expectEqual(@as(i64, 0), try solution.dispatch(Calculator, &.{ "len", "" }));
}

test "dispatch calls void commands" {
    Calculator.pings = 0;
    try std.testing.expectEqual(@as(i64, 0), try solution.dispatch(Calculator, &.{"ping"}));
    _ = try solution.dispatch(Calculator, &.{"ping"});
    try std.testing.expectEqual(@as(u32, 2), Calculator.pings);
}

test "dispatch reports unknown commands" {
    try std.testing.expectError(error.UnknownCommand, solution.dispatch(Calculator, &.{}));
    try std.testing.expectError(error.UnknownCommand, solution.dispatch(Calculator, &.{"nope"}));
    try std.testing.expectError(error.UnknownCommand, solution.dispatch(Calculator, &.{"hidden"}));
    try std.testing.expectError(error.UnknownCommand, solution.dispatch(Calculator, &.{"name"}));
    try std.testing.expectError(error.UnknownCommand, solution.dispatch(Calculator, &.{"pings"}));
    try std.testing.expectError(error.UnknownCommand, solution.dispatch(Empty, &.{"add"}));
}

test "dispatch reports wrong argument counts" {
    try std.testing.expectError(error.WrongArgumentCount, solution.dispatch(Calculator, &.{ "add", "1" }));
    try std.testing.expectError(error.WrongArgumentCount, solution.dispatch(Calculator, &.{ "add", "1", "2", "3" }));
    try std.testing.expectError(error.WrongArgumentCount, solution.dispatch(Calculator, &.{ "answer", "1" }));
}

test "dispatch reports malformed integers" {
    try std.testing.expectError(error.InvalidArgument, solution.dispatch(Calculator, &.{ "add", "x", "1" }));
    try std.testing.expectError(error.InvalidArgument, solution.dispatch(Calculator, &.{ "add", "", "1" }));
    try std.testing.expectError(error.InvalidArgument, solution.dispatch(Calculator, &.{ "add", "-", "1" }));
    try std.testing.expectError(error.InvalidArgument, solution.dispatch(Calculator, &.{ "add", "1a", "1" }));
}

test "dispatch reports integers out of range" {
    try std.testing.expectError(error.InvalidArgument, solution.dispatch(Calculator, &.{ "isEven", "256" }));
    try std.testing.expectError(error.InvalidArgument, solution.dispatch(Calculator, &.{ "isEven", "-1" }));
    try std.testing.expectError(error.InvalidArgument, solution.dispatch(Calculator, &.{ "add", "2147483648", "0" }));
    try std.testing.expectError(error.InvalidArgument, solution.dispatch(Calculator, &.{ "add", "99999999999999999999999", "0" }));
}

test "dispatch reports malformed bools" {
    try std.testing.expectError(error.InvalidArgument, solution.dispatch(Calculator, &.{ "choose", "yes", "1", "2" }));
    try std.testing.expectError(error.InvalidArgument, solution.dispatch(Calculator, &.{ "choose", "True", "1", "2" }));
}
