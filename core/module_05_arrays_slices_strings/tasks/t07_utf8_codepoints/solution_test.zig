const std = @import("std");
const solution = @import("solution.zig");

test "codepointCount counts ASCII bytes" {
    try std.testing.expectEqual(@as(usize, 3), try solution.codepointCount("zig"));
    try std.testing.expectEqual(@as(usize, 0), try solution.codepointCount(""));
}

test "codepointCount counts multi-byte code points once" {
    try std.testing.expectEqual(@as(usize, 4), try solution.codepointCount("caf\u{e9}"));
    try std.testing.expectEqual(@as(usize, 3), try solution.codepointCount("1€😀"));
}

test "codepointCount rejects invalid UTF-8" {
    try std.testing.expectError(error.InvalidUtf8, solution.codepointCount("\xff"));
    try std.testing.expectError(error.InvalidUtf8, solution.codepointCount("ab\xe2\x82"));
    try std.testing.expectError(error.InvalidUtf8, solution.codepointCount("\xc0\xaf"));
    try std.testing.expectError(error.InvalidUtf8, solution.codepointCount("\xed\xa0\x80"));
}

test "firstCodepoint decodes the first code point" {
    try std.testing.expectEqual(@as(?u21, 'z'), solution.firstCodepoint("zig"));
    try std.testing.expectEqual(@as(?u21, '€'), solution.firstCodepoint("€5"));
    try std.testing.expectEqual(@as(?u21, 0x1F600), solution.firstCodepoint("😀!"));
}

test "firstCodepoint of empty text is null" {
    try std.testing.expectEqual(@as(?u21, null), solution.firstCodepoint(""));
}

test "containsCodepoint finds code points" {
    try std.testing.expect(solution.containsCodepoint("price: 5€", '€'));
    try std.testing.expect(solution.containsCodepoint("caf\u{e9}", 0xE9));
    try std.testing.expect(solution.containsCodepoint("a😀", '😀'));
}

test "containsCodepoint does not match partial bytes" {
    try std.testing.expect(!solution.containsCodepoint("€", 0xE2));
    try std.testing.expect(!solution.containsCodepoint("", 'a'));
    try std.testing.expect(!solution.containsCodepoint("abc", 'd'));
}

test "encode writes 1 to 4 bytes" {
    var out: [4]u8 = undefined;
    try std.testing.expectEqualSlices(u8, "A", try solution.encode('A', &out));
    try std.testing.expectEqualSlices(u8, "\xc3\xa9", try solution.encode(0xE9, &out));
    try std.testing.expectEqualSlices(u8, "\xe2\x82\xac", try solution.encode('€', &out));
    try std.testing.expectEqualSlices(u8, "\xf0\x9f\x98\x80", try solution.encode('😀', &out));
}

test "encode handles the code point limits" {
    var out: [4]u8 = undefined;
    try std.testing.expectEqualSlices(u8, "\x00", try solution.encode(0, &out));
    try std.testing.expectEqualSlices(u8, "\xf4\x8f\xbf\xbf", try solution.encode(0x10FFFF, &out));
}

test "encode rejects invalid code points" {
    var out: [4]u8 = undefined;
    try std.testing.expectError(error.InvalidCodepoint, solution.encode(0xD800, &out));
    try std.testing.expectError(error.InvalidCodepoint, solution.encode(0xDFFF, &out));
    try std.testing.expectError(error.InvalidCodepoint, solution.encode(0x110000, &out));
}

test "encode returns NoSpaceLeft when out is too short" {
    var out: [2]u8 = undefined;
    try std.testing.expectError(error.NoSpaceLeft, solution.encode('€', &out));
    try std.testing.expectError(error.NoSpaceLeft, solution.encode('A', out[0..0]));
}

test "encode prefers InvalidCodepoint over NoSpaceLeft" {
    var out: [1]u8 = undefined;
    try std.testing.expectError(error.InvalidCodepoint, solution.encode(0xD800, &out));
}

test "reverseCodepoints keeps multi-byte sequences intact" {
    var out: [16]u8 = undefined;
    try std.testing.expectEqualStrings("😀€a", solution.reverseCodepoints("a€😀", &out));
    try std.testing.expectEqualStrings("\u{e9}fac", solution.reverseCodepoints("caf\u{e9}", &out));
}

test "reverseCodepoints handles short text" {
    var out: [4]u8 = undefined;
    try std.testing.expectEqualStrings("", solution.reverseCodepoints("", &out));
    try std.testing.expectEqualStrings("€", solution.reverseCodepoints("€", &out));
}
