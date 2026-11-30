const std = @import("std");
const solution = @import("solution.zig");

test "isIgnorable accepts blank lines" {
    try std.testing.expect(solution.isIgnorable(""));
    try std.testing.expect(solution.isIgnorable("    "));
}

test "isIgnorable accepts comments" {
    try std.testing.expect(solution.isIgnorable("# port=80"));
    try std.testing.expect(solution.isIgnorable("   #"));
}

test "isIgnorable rejects settings" {
    try std.testing.expect(!solution.isIgnorable("port=80"));
    try std.testing.expect(!solution.isIgnorable("  port = 80 # web"));
    try std.testing.expect(!solution.isIgnorable("="));
}

test "findEquals finds the first equals sign" {
    try std.testing.expectEqual(@as(?usize, 4), solution.findEquals("port=80"));
    try std.testing.expectEqual(@as(?usize, 1), solution.findEquals("a=b=c"));
    try std.testing.expectEqual(@as(?usize, 0), solution.findEquals("="));
}

test "findEquals returns null without an equals sign" {
    try std.testing.expectEqual(@as(?usize, null), solution.findEquals("port 80"));
    try std.testing.expectEqual(@as(?usize, null), solution.findEquals(""));
}

test "keyMatches compares trimmed keys" {
    try std.testing.expect(try solution.keyMatches("port=80", "port"));
    try std.testing.expect(try solution.keyMatches("  port  = 80", "port"));
    try std.testing.expect(try solution.keyMatches("port=", "port"));
}

test "keyMatches rejects different keys" {
    try std.testing.expect(!try solution.keyMatches("port=80", "host"));
    try std.testing.expect(!try solution.keyMatches("port=80", "por"));
    try std.testing.expect(!try solution.keyMatches("port=80", "ports"));
    try std.testing.expect(!try solution.keyMatches("Port=80", "port"));
    try std.testing.expect(!try solution.keyMatches("my port=80", "port"));
}

test "keyMatches reports a missing equals sign" {
    try std.testing.expectError(error.MissingEquals, solution.keyMatches("port 80", "port"));
    try std.testing.expectError(error.MissingEquals, solution.keyMatches("", "port"));
}

test "keyMatches reports an empty key" {
    try std.testing.expectError(error.EmptyKey, solution.keyMatches("=80", "port"));
    try std.testing.expectError(error.EmptyKey, solution.keyMatches("   = 80", "port"));
}

test "numberValue parses trimmed numbers" {
    try std.testing.expectEqual(@as(u32, 8080), try solution.numberValue("port=8080"));
    try std.testing.expectEqual(@as(u32, 30), try solution.numberValue(" timeout =  30  "));
    try std.testing.expectEqual(@as(u32, 0), try solution.numberValue("n=000"));
    try std.testing.expectEqual(@as(u32, 4_294_967_295), try solution.numberValue("n=4294967295"));
}

test "numberValue reports structural errors in order" {
    try std.testing.expectError(error.MissingEquals, solution.numberValue("port"));
    try std.testing.expectError(error.EmptyKey, solution.numberValue(" ="));
    try std.testing.expectError(error.EmptyValue, solution.numberValue("port="));
    try std.testing.expectError(error.EmptyValue, solution.numberValue("port =   "));
}

test "numberValue reports invalid numbers" {
    try std.testing.expectError(error.InvalidNumber, solution.numberValue("port=80a"));
    try std.testing.expectError(error.InvalidNumber, solution.numberValue("port=8 0"));
    try std.testing.expectError(error.InvalidNumber, solution.numberValue("port=-1"));
    try std.testing.expectError(error.InvalidNumber, solution.numberValue("port=1.5"));
    try std.testing.expectError(error.InvalidNumber, solution.numberValue("a=b=1"));
}

test "numberValue reports overflow" {
    try std.testing.expectError(error.Overflow, solution.numberValue("n=4294967296"));
    try std.testing.expectError(error.Overflow, solution.numberValue("n=99999999999999999999"));
}

test "numberValue returns the first value error from the left" {
    try std.testing.expectError(error.Overflow, solution.numberValue("n=5000000000x"));
    try std.testing.expectError(error.InvalidNumber, solution.numberValue("n=x5000000000"));
}

test "boolValue parses true and false" {
    try std.testing.expectEqual(true, try solution.boolValue("debug=true"));
    try std.testing.expectEqual(false, try solution.boolValue(" debug = false "));
}

test "boolValue reports invalid booleans" {
    try std.testing.expectError(error.InvalidBool, solution.boolValue("debug=TRUE"));
    try std.testing.expectError(error.InvalidBool, solution.boolValue("debug=1"));
    try std.testing.expectError(error.InvalidBool, solution.boolValue("debug=tru"));
    try std.testing.expectError(error.InvalidBool, solution.boolValue("debug=truee"));
    try std.testing.expectError(error.InvalidBool, solution.boolValue("debug=t rue"));
}

test "boolValue reports structural errors" {
    try std.testing.expectError(error.MissingEquals, solution.boolValue("debug"));
    try std.testing.expectError(error.EmptyKey, solution.boolValue("=true"));
    try std.testing.expectError(error.EmptyValue, solution.boolValue("debug= "));
}

test "lookupNumber returns the value of a matching key" {
    try std.testing.expectEqual(@as(?u32, 8080), try solution.lookupNumber("port = 8080", "port"));
}

test "lookupNumber returns null for another key" {
    try std.testing.expectEqual(@as(?u32, null), try solution.lookupNumber("host = example", "port"));
    try std.testing.expectEqual(@as(?u32, null), try solution.lookupNumber("host =", "port"));
}

test "lookupNumber reports errors" {
    try std.testing.expectError(error.MissingEquals, solution.lookupNumber("port", "port"));
    try std.testing.expectError(error.EmptyKey, solution.lookupNumber("= 80", "port"));
    try std.testing.expectError(error.EmptyValue, solution.lookupNumber("port =", "port"));
    try std.testing.expectError(error.InvalidNumber, solution.lookupNumber("port = http", "port"));
    try std.testing.expectError(error.Overflow, solution.lookupNumber("port = 4294967296", "port"));
}

test "numberOr returns the value of a matching key" {
    try std.testing.expectEqual(@as(u32, 8080), solution.numberOr("port=8080", "port", 80));
}

test "numberOr returns the default for another key or any error" {
    try std.testing.expectEqual(@as(u32, 80), solution.numberOr("host=x", "port", 80));
    try std.testing.expectEqual(@as(u32, 80), solution.numberOr("port", "port", 80));
    try std.testing.expectEqual(@as(u32, 80), solution.numberOr("port=", "port", 80));
    try std.testing.expectEqual(@as(u32, 80), solution.numberOr("port=x", "port", 80));
    try std.testing.expectEqual(@as(u32, 80), solution.numberOr("port=4294967296", "port", 80));
}
