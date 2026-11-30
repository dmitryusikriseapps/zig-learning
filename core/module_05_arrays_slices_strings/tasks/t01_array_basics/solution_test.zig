const std = @import("std");
const solution = @import("solution.zig");

test "sum adds all elements" {
    try std.testing.expectEqual(@as(i32, 15), solution.sum(.{ 1, 2, 3, 4, 5 }));
    try std.testing.expectEqual(@as(i32, 0), solution.sum(.{ 0, 0, 0, 0, 0 }));
    try std.testing.expectEqual(@as(i32, -3), solution.sum(.{ -1, 2, -3, 4, -5 }));
}

test "reversed reverses the order" {
    try std.testing.expectEqual([4]u8{ 4, 3, 2, 1 }, solution.reversed(.{ 1, 2, 3, 4 }));
    try std.testing.expectEqual([4]u8{ 7, 7, 7, 7 }, solution.reversed(.{ 7, 7, 7, 7 }));
}

test "reversed leaves the argument unchanged" {
    const original = [_]u8{ 'a', 'b', 'c', 'd' };
    const result = solution.reversed(original);
    try std.testing.expectEqualSlices(u8, "abcd", &original);
    try std.testing.expectEqualSlices(u8, "dcba", &result);
}

test "concat joins both arrays" {
    try std.testing.expectEqual([5]u16{ 1, 2, 3, 4, 5 }, solution.concat(.{ 1, 2 }, .{ 3, 4, 5 }));
    try std.testing.expectEqual([5]u16{ 65_535, 0, 0, 0, 65_535 }, solution.concat(.{ 65_535, 0 }, .{ 0, 0, 65_535 }));
}

test "filled repeats the value" {
    try std.testing.expectEqual([8]u8{ 9, 9, 9, 9, 9, 9, 9, 9 }, solution.filled(9));
    try std.testing.expectEqual([8]u8{ 0, 0, 0, 0, 0, 0, 0, 0 }, solution.filled(0));
}

test "countEqual counts matches" {
    try std.testing.expectEqual(@as(usize, 3), solution.countEqual(.{ 1, 2, 1, 3, 1, 4 }, 1));
    try std.testing.expectEqual(@as(usize, 6), solution.countEqual(.{ 5, 5, 5, 5, 5, 5 }, 5));
}

test "countEqual returns 0 without matches" {
    try std.testing.expectEqual(@as(usize, 0), solution.countEqual(.{ 1, 2, 3, 4, 5, 6 }, 0));
}

test "isPalindrome detects palindromes" {
    try std.testing.expect(solution.isPalindrome("level".*));
    try std.testing.expect(solution.isPalindrome(.{ 1, 1, 1, 1, 1 }));
    try std.testing.expect(solution.isPalindrome(.{ 1, 2, 9, 2, 1 }));
}

test "isPalindrome rejects non-palindromes" {
    try std.testing.expect(!solution.isPalindrome("hello".*));
    try std.testing.expect(!solution.isPalindrome(.{ 1, 2, 3, 2, 2 }));
}
