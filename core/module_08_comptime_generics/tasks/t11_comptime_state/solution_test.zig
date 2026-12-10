const std = @import("std");
const solution = @import("solution.zig");

test "join joins parts with a separator" {
    try std.testing.expectEqualStrings("a, b, c", solution.join(&.{ "a", "b", "c" }, ", "));
    try std.testing.expectEqualStrings("usr/local/bin", solution.join(&.{ "usr", "local", "bin" }, "/"));
    try std.testing.expectEqualStrings("onetwo", solution.join(&.{ "one", "two" }, ""));
}

test "join of one part or no parts" {
    try std.testing.expectEqualStrings("alone", solution.join(&.{"alone"}, ", "));
    try std.testing.expectEqualStrings("", solution.join(&.{}, ", "));
}

test "join keeps empty parts" {
    try std.testing.expectEqualStrings(",,x", solution.join(&.{ "", "", "x" }, ","));
}

test "snakeToCamel converts snake_case names" {
    try std.testing.expectEqualStrings("maxLineLen", solution.snakeToCamel("max_line_len"));
    try std.testing.expectEqualStrings("readU32", solution.snakeToCamel("read_u32"));
    try std.testing.expectEqualStrings("isOk", solution.snakeToCamel("is_ok"));
}

test "snakeToCamel keeps names without underscores" {
    try std.testing.expectEqualStrings("name", solution.snakeToCamel("name"));
    try std.testing.expectEqualStrings("x", solution.snakeToCamel("x"));
}

test "polynomial evaluates lowest degree first" {
    var x: i64 = 2;
    _ = &x;
    try std.testing.expectEqual(@as(i64, 3), solution.polynomial(.{ 1, 1 }, x));
    try std.testing.expectEqual(@as(i64, 17), solution.polynomial(.{ 1, 0, 4 }, x));
    try std.testing.expectEqual(@as(i64, 11), solution.polynomial(.{ 5, -1, 2 }, x));
    try std.testing.expectEqual(@as(i64, -26), solution.polynomial(.{ 6, 0, 0, -4 }, x));
}

test "polynomial accepts mixed integer types and negative x" {
    var x: i64 = -3;
    _ = &x;
    try std.testing.expectEqual(@as(i64, 25), solution.polynomial(.{ @as(u8, 1), @as(i16, -2), @as(i32, 2) }, x));
    try std.testing.expectEqual(@as(i64, -1_000_000_000_000), solution.polynomial(.{ 0, 0, 0, @as(i64, -1) }, x + 10_003));
}

test "polynomial of a constant or no coefficients" {
    var x: i64 = 123;
    _ = &x;
    try std.testing.expectEqual(@as(i64, 7), solution.polynomial(.{7}, x));
    try std.testing.expectEqual(@as(i64, 0), solution.polynomial(.{}, x));
}

test "parseCommand finds names and aliases" {
    try std.testing.expectEqual(@as(?solution.Command, .help), solution.parseCommand("help"));
    try std.testing.expectEqual(@as(?solution.Command, .help), solution.parseCommand("?"));
    try std.testing.expectEqual(@as(?solution.Command, .list), solution.parseCommand("list"));
    try std.testing.expectEqual(@as(?solution.Command, .list), solution.parseCommand("ls"));
    try std.testing.expectEqual(@as(?solution.Command, .add), solution.parseCommand("add"));
    try std.testing.expectEqual(@as(?solution.Command, .remove), solution.parseCommand("remove"));
    try std.testing.expectEqual(@as(?solution.Command, .remove), solution.parseCommand("rm"));
    try std.testing.expectEqual(@as(?solution.Command, .quit), solution.parseCommand("quit"));
    try std.testing.expectEqual(@as(?solution.Command, .quit), solution.parseCommand("exit"));
    try std.testing.expectEqual(@as(?solution.Command, .quit), solution.parseCommand("q"));
}

test "parseCommand rejects unknown names" {
    try std.testing.expectEqual(@as(?solution.Command, null), solution.parseCommand(""));
    try std.testing.expectEqual(@as(?solution.Command, null), solution.parseCommand("Help"));
    try std.testing.expectEqual(@as(?solution.Command, null), solution.parseCommand("lis"));
    try std.testing.expectEqual(@as(?solution.Command, null), solution.parseCommand("removed"));
}

test "commands holds exactly the ten names" {
    try std.testing.expectEqual(@as(usize, 10), solution.commands.keys().len);
}

test "isKeyword recognizes every listed keyword" {
    for (solution.keyword_list) |word| {
        try std.testing.expect(solution.isKeyword(word));
    }
    try std.testing.expectEqual(solution.keyword_list.len, solution.keywords.keys().len);
}

test "isKeyword rejects other words" {
    try std.testing.expect(!solution.isKeyword(""));
    try std.testing.expect(!solution.isKeyword("Const"));
    try std.testing.expect(!solution.isKeyword("constant"));
    try std.testing.expect(!solution.isKeyword("fun"));
}
