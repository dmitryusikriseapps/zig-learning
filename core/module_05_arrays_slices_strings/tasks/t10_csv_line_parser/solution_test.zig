const std = @import("std");
const solution = @import("solution.zig");

fn expectFields(expected: []const []const u8, actual: []const []const u8) !void {
    try std.testing.expectEqual(expected.len, actual.len);
    for (expected, actual) |e, a| try std.testing.expectEqualStrings(e, a);
}

test "parseLine splits unquoted fields" {
    var storage: [64]u8 = undefined;
    var fields: [8][]const u8 = undefined;
    try expectFields(&.{ "id", "name", "price" }, try solution.parseLine("id,name,price", &storage, &fields));
}

test "parseLine keeps empty fields" {
    var storage: [64]u8 = undefined;
    var fields: [8][]const u8 = undefined;
    try expectFields(&.{""}, try solution.parseLine("", &storage, &fields));
    try expectFields(&.{ "a", "", "b", "" }, try solution.parseLine("a,,b,", &storage, &fields));
    try expectFields(&.{ "", "" }, try solution.parseLine(",", &storage, &fields));
}

test "parseLine keeps spaces in unquoted fields" {
    var storage: [64]u8 = undefined;
    var fields: [8][]const u8 = undefined;
    try expectFields(&.{ " a ", "b " }, try solution.parseLine(" a ,b ", &storage, &fields));
}

test "parseLine decodes quoted fields" {
    var storage: [64]u8 = undefined;
    var fields: [8][]const u8 = undefined;
    try expectFields(&.{ "1", "Smith, John", "5" }, try solution.parseLine("1,\"Smith, John\",5", &storage, &fields));
    try expectFields(&.{ "say \"hi\"", "" }, try solution.parseLine("\"say \"\"hi\"\"\",\"\"", &storage, &fields));
}

test "parseLine stores field contents in storage" {
    var storage: [64]u8 = undefined;
    var fields: [8][]const u8 = undefined;
    const result = try solution.parseLine("ab,\"c\"", &storage, &fields);
    try std.testing.expectEqual(@as([*]const []const u8, &fields), result.ptr);
    try std.testing.expectEqual(@as([*]const u8, &storage), result[0].ptr);
    try std.testing.expectEqualStrings("abc", storage[0..3]);
}

test "parseLine fits storage and fields exactly" {
    var storage: [4]u8 = undefined;
    var fields: [2][]const u8 = undefined;
    try expectFields(&.{ "a\"b", "c" }, try solution.parseLine("\"a\"\"b\",c", &storage, &fields));
}

test "parseLine returns UnterminatedQuote" {
    var storage: [64]u8 = undefined;
    var fields: [8][]const u8 = undefined;
    try std.testing.expectError(error.UnterminatedQuote, solution.parseLine("a,\"bc", &storage, &fields));
    try std.testing.expectError(error.UnterminatedQuote, solution.parseLine("\"ab\"\"", &storage, &fields));
}

test "parseLine returns InvalidQuote" {
    var storage: [64]u8 = undefined;
    var fields: [8][]const u8 = undefined;
    try std.testing.expectError(error.InvalidQuote, solution.parseLine("a\"b,c", &storage, &fields));
    try std.testing.expectError(error.InvalidQuote, solution.parseLine("\"ab\"c,d", &storage, &fields));
    try std.testing.expectError(error.InvalidQuote, solution.parseLine("x, \"y\"", &storage, &fields));
}

test "parseLine returns TooManyFields" {
    var storage: [64]u8 = undefined;
    var fields: [2][]const u8 = undefined;
    try std.testing.expectError(error.TooManyFields, solution.parseLine("a,b,c", &storage, &fields));
    try std.testing.expectError(error.TooManyFields, solution.parseLine("a,b,", &storage, &fields));
}

test "parseLine returns NoSpaceLeft" {
    var storage: [3]u8 = undefined;
    var fields: [8][]const u8 = undefined;
    try std.testing.expectError(error.NoSpaceLeft, solution.parseLine("ab,cd", &storage, &fields));
    try std.testing.expectError(error.NoSpaceLeft, solution.parseLine("\"abcd\"", &storage, &fields));
}

test "parseLine reports the first problem" {
    var storage: [2]u8 = undefined;
    var fields: [8][]const u8 = undefined;
    try std.testing.expectError(error.InvalidQuote, solution.parseLine("\"a\"b,cdef", &storage, &fields));
    try std.testing.expectError(error.NoSpaceLeft, solution.parseLine("abc,\"d", &storage, &fields));
}

test "findColumn matches trimmed names ignoring case" {
    const header = [_][]const u8{ "id", " Name ", "PRICE", "name" };
    try std.testing.expectEqual(@as(?usize, 0), solution.findColumn(&header, "id"));
    try std.testing.expectEqual(@as(?usize, 1), solution.findColumn(&header, "name"));
    try std.testing.expectEqual(@as(?usize, 2), solution.findColumn(&header, "Price"));
}

test "findColumn returns null for unknown names" {
    const header = [_][]const u8{ "id", "name" };
    try std.testing.expectEqual(@as(?usize, null), solution.findColumn(&header, "nam"));
    try std.testing.expectEqual(@as(?usize, null), solution.findColumn(&.{}, "id"));
}

test "writeLine joins plain fields" {
    var out: [64]u8 = undefined;
    try std.testing.expectEqualStrings("a,b,c", try solution.writeLine(&.{ "a", "b", "c" }, &out));
    try std.testing.expectEqualStrings(",", try solution.writeLine(&.{ "", "" }, &out));
    try std.testing.expectEqualStrings("", try solution.writeLine(&.{}, &out));
}

test "writeLine quotes fields with commas or quotes" {
    var out: [64]u8 = undefined;
    try std.testing.expectEqualStrings("1,\"Smith, John\",\"say \"\"hi\"\"\"", try solution.writeLine(&.{ "1", "Smith, John", "say \"hi\"" }, &out));
}

test "writeLine returns NoSpaceLeft" {
    var out: [4]u8 = undefined;
    try std.testing.expectError(error.NoSpaceLeft, solution.writeLine(&.{ "ab", "cd" }, &out));
    try std.testing.expectError(error.NoSpaceLeft, solution.writeLine(&.{"a,b"}, &out));
}

test "parseLine reverses writeLine" {
    const original = [_][]const u8{ "plain", "with, comma", "\"quoted\"", "", "end" };
    var line: [64]u8 = undefined;
    var storage: [64]u8 = undefined;
    var fields: [8][]const u8 = undefined;
    const text = try solution.writeLine(&original, &line);
    try expectFields(&original, try solution.parseLine(text, &storage, &fields));
}
