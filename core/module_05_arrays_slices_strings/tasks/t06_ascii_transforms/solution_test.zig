const std = @import("std");
const solution = @import("solution.zig");

test "toUpperInto uppercases letters only" {
    var out: [32]u8 = undefined;
    try std.testing.expectEqualStrings("HELLO, ZIG 0.17!", solution.toUpperInto("Hello, zig 0.17!", &out));
}

test "toUpperInto writes to the start of out" {
    var out: [4]u8 = @splat('-');
    const result = solution.toUpperInto("ab", &out);
    try std.testing.expectEqual(@as([*]u8, &out), result.ptr);
    try std.testing.expectEqualStrings("AB--", &out);
}

test "toUpperInto handles empty text" {
    var out: [1]u8 = undefined;
    try std.testing.expectEqual(@as(usize, 0), solution.toUpperInto("", &out).len);
}

test "lowerInPlace lowercases letters only" {
    var text = "MiXeD Case 42 ÄÖ".*;
    solution.lowerInPlace(&text);
    try std.testing.expectEqualStrings("mixed case 42 ÄÖ", &text);
}

test "lowerInPlace accepts empty text" {
    var text = [_]u8{};
    solution.lowerInPlace(&text);
    try std.testing.expectEqual(@as(usize, 0), text.len);
}

test "capitalizeWords capitalizes each word" {
    var out: [32]u8 = undefined;
    try std.testing.expectEqualStrings("Hello Big World", solution.capitalizeWords("hello bIG wORLD", &out));
}

test "capitalizeWords keeps whitespace and non-letters" {
    var out: [32]u8 = undefined;
    try std.testing.expectEqualStrings("  Two\tWords\n", solution.capitalizeWords("  two\twORDS\n", &out));
    try std.testing.expectEqualStrings("42nd Street", solution.capitalizeWords("42ND street", &out));
}

test "capitalizeWords handles empty text" {
    var out: [1]u8 = undefined;
    try std.testing.expectEqual(@as(usize, 0), solution.capitalizeWords("", &out).len);
}

test "trimWhitespace trims both ends" {
    try std.testing.expectEqualStrings("a b", solution.trimWhitespace(" \t a b \r\n"));
    try std.testing.expectEqualStrings("abc", solution.trimWhitespace("abc"));
}

test "trimWhitespace of only whitespace is empty" {
    try std.testing.expectEqualStrings("", solution.trimWhitespace(" \n\t "));
    try std.testing.expectEqualStrings("", solution.trimWhitespace(""));
}

test "equalIgnoreCase ignores ASCII case" {
    try std.testing.expect(solution.equalIgnoreCase("Zig", "zIG"));
    try std.testing.expect(solution.equalIgnoreCase("", ""));
    try std.testing.expect(solution.equalIgnoreCase("a-1", "A-1"));
}

test "equalIgnoreCase rejects different text" {
    try std.testing.expect(!solution.equalIgnoreCase("zig", "zag"));
    try std.testing.expect(!solution.equalIgnoreCase("zig", "zigs"));
}

test "isIdentifier accepts identifiers" {
    try std.testing.expect(solution.isIdentifier("x"));
    try std.testing.expect(solution.isIdentifier("_private"));
    try std.testing.expect(solution.isIdentifier("camelCase42"));
    try std.testing.expect(solution.isIdentifier("snake_case_2"));
}

test "isIdentifier rejects non-identifiers" {
    try std.testing.expect(!solution.isIdentifier(""));
    try std.testing.expect(!solution.isIdentifier("2fast"));
    try std.testing.expect(!solution.isIdentifier("with space"));
    try std.testing.expect(!solution.isIdentifier("dash-ed"));
}
