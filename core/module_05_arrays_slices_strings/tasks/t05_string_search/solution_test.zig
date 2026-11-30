const std = @import("std");
const solution = @import("solution.zig");

test "contains finds substrings" {
    try std.testing.expect(solution.contains("hello world", "o w"));
    try std.testing.expect(solution.contains("hello", "hello"));
    try std.testing.expect(!solution.contains("hello", "hello!"));
    try std.testing.expect(!solution.contains("", "a"));
}

test "contains accepts an empty needle" {
    try std.testing.expect(solution.contains("abc", ""));
    try std.testing.expect(solution.contains("", ""));
}

test "countOccurrences counts non-overlapping matches" {
    try std.testing.expectEqual(@as(usize, 3), solution.countOccurrences("a-b-c-d", "-"));
    try std.testing.expectEqual(@as(usize, 2), solution.countOccurrences("aaaa", "aa"));
    try std.testing.expectEqual(@as(usize, 1), solution.countOccurrences("aaa", "aa"));
}

test "countOccurrences returns 0 without matches" {
    try std.testing.expectEqual(@as(usize, 0), solution.countOccurrences("abc", "x"));
    try std.testing.expectEqual(@as(usize, 0), solution.countOccurrences("", "x"));
}

test "stripPrefix removes a present prefix" {
    try std.testing.expectEqualStrings("world", solution.stripPrefix("hello world", "hello "));
    try std.testing.expectEqualStrings("", solution.stripPrefix("abc", "abc"));
}

test "stripPrefix keeps text without the prefix" {
    try std.testing.expectEqualStrings("hello", solution.stripPrefix("hello", "help"));
    try std.testing.expectEqualStrings("hi", solution.stripPrefix("hi", "hi!"));
    try std.testing.expectEqualStrings("abc", solution.stripPrefix("abc", ""));
}

test "fileExtension returns the part after the last dot" {
    try std.testing.expectEqualStrings("zig", solution.fileExtension("main.zig").?);
    try std.testing.expectEqualStrings("gz", solution.fileExtension("archive.tar.gz").?);
    try std.testing.expectEqualStrings("bashrc", solution.fileExtension(".bashrc").?);
    try std.testing.expectEqualStrings("", solution.fileExtension("file.").?);
}

test "fileExtension returns null without a dot" {
    try std.testing.expectEqual(@as(?[]const u8, null), solution.fileExtension("Makefile"));
    try std.testing.expectEqual(@as(?[]const u8, null), solution.fileExtension(""));
}

test "nthField returns the requested field" {
    try std.testing.expectEqualStrings("a", solution.nthField("a,b,c", ',', 0).?);
    try std.testing.expectEqualStrings("c", solution.nthField("a,b,c", ',', 2).?);
    try std.testing.expectEqualStrings("whole", solution.nthField("whole", ',', 0).?);
}

test "nthField keeps empty fields" {
    try std.testing.expectEqualStrings("", solution.nthField("a,,b", ',', 1).?);
    try std.testing.expectEqualStrings("", solution.nthField("a,b,", ',', 2).?);
    try std.testing.expectEqualStrings("", solution.nthField("", ',', 0).?);
}

test "nthField returns null past the last field" {
    try std.testing.expectEqual(@as(?[]const u8, null), solution.nthField("a,b,c", ',', 3));
    try std.testing.expectEqual(@as(?[]const u8, null), solution.nthField("", ',', 1));
}

test "longestToken finds the longest run" {
    try std.testing.expectEqualStrings("three", solution.longestToken("one  three two", ' '));
    try std.testing.expectEqualStrings("abc", solution.longestToken("abc", ' '));
}

test "longestToken prefers the first of equal runs" {
    try std.testing.expectEqualStrings("ab", solution.longestToken("/ab/cd/e", '/'));
}

test "longestToken returns empty without tokens" {
    try std.testing.expectEqual(@as(usize, 0), solution.longestToken("", ' ').len);
    try std.testing.expectEqual(@as(usize, 0), solution.longestToken("   ", ' ').len);
}
