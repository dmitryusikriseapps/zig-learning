const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

test "countVowels passes a zero-terminated slice" {
    try std.testing.expectEqual(@as(usize, 5), solution.countVowels("Education"));
    try std.testing.expectEqual(@as(usize, 0), solution.countVowels("rhythm"));
    try std.testing.expectEqual(@as(usize, 0), solution.countVowels(""));
}

test "countVowelsAlloc terminates a plain slice" {
    const text = "AEIOU and sometimes y";
    try std.testing.expectEqual(@as(usize, 10), try solution.countVowelsAlloc(gpa, text[0..]));
    try std.testing.expectEqual(@as(usize, 2), try solution.countVowelsAlloc(gpa, text[0..2]));
    try std.testing.expectEqual(@as(usize, 0), try solution.countVowelsAlloc(gpa, ""));
}

test "countVowelsAlloc stops at an embedded zero" {
    try std.testing.expectEqual(@as(usize, 1), try solution.countVowelsAlloc(gpa, "ab\x00eio"));
}

test "countVowelsAlloc reports allocation failure" {
    try std.testing.expectError(error.OutOfMemory, solution.countVowelsAlloc(std.testing.failing_allocator, "abc"));
}

test "colorName converts C strings to slices" {
    try std.testing.expectEqualStrings("red", solution.colorName(0).?);
    try std.testing.expectEqualStrings("green", solution.colorName(1).?);
    try std.testing.expectEqualStrings("blue", solution.colorName(2).?);
}

test "colorName maps NULL to null" {
    try std.testing.expectEqual(@as(?[]const u8, null), solution.colorName(3));
    try std.testing.expectEqual(@as(?[]const u8, null), solution.colorName(-1));
}

test "upperCopy returns a converted zero-terminated copy" {
    const text = "Hello, Zig 0.17!";
    const upper = try solution.upperCopy(gpa, text);
    defer gpa.free(upper);
    try std.testing.expectEqualStrings("HELLO, ZIG 0.17!", upper);
    try std.testing.expectEqual(@as(u8, 0), upper[upper.len]);
    try std.testing.expectEqualStrings("Hello, Zig 0.17!", text);
}

test "upperCopy of empty text" {
    const upper = try solution.upperCopy(gpa, "");
    defer gpa.free(upper);
    try std.testing.expectEqual(@as(usize, 0), upper.len);
}

test "upperCopy reports allocation failure" {
    try std.testing.expectError(error.OutOfMemory, solution.upperCopy(std.testing.failing_allocator, "abc"));
}

test "findChar maps -1 to null" {
    try std.testing.expectEqual(@as(?usize, 0), solution.findChar("zig", 'z'));
    try std.testing.expectEqual(@as(?usize, 2), solution.findChar("zig", 'g'));
    try std.testing.expectEqual(@as(?usize, 2), solution.findChar("banana", 'n'));
    try std.testing.expectEqual(@as(?usize, null), solution.findChar("zig", 'x'));
    try std.testing.expectEqual(@as(?usize, null), solution.findChar("", 'x'));
}

test "cLength measures up to the terminator" {
    try std.testing.expectEqual(@as(usize, 3), solution.cLength("abc"));
    try std.testing.expectEqual(@as(usize, 0), solution.cLength(""));
    const buffer = [_:0]u8{ 'h', 'i', 0, 'x' };
    try std.testing.expectEqual(@as(usize, 2), solution.cLength(&buffer));
}
