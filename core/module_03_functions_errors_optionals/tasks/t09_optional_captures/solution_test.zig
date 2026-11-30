const std = @import("std");
const solution = @import("solution.zig");

test "start resets the cursor" {
    solution.position = 5;
    solution.start("abc");
    try std.testing.expectEqualStrings("abc", solution.input);
    try std.testing.expectEqual(@as(usize, 0), solution.position);
}

test "nextByte reads every byte and then null" {
    solution.start("ab");
    try std.testing.expectEqual(@as(?u8, 'a'), solution.nextByte());
    try std.testing.expectEqual(@as(?u8, 'b'), solution.nextByte());
    try std.testing.expectEqual(@as(?u8, null), solution.nextByte());
    try std.testing.expectEqual(@as(?u8, null), solution.nextByte());
    try std.testing.expectEqual(@as(usize, 2), solution.position);
}

test "nextByte returns null for empty input" {
    solution.start("");
    try std.testing.expectEqual(@as(?u8, null), solution.nextByte());
}

test "peekByte does not advance" {
    solution.start("xy");
    try std.testing.expectEqual(@as(?u8, 'x'), solution.peekByte());
    try std.testing.expectEqual(@as(?u8, 'x'), solution.peekByte());
    try std.testing.expectEqual(@as(usize, 0), solution.position);
    _ = solution.nextByte();
    _ = solution.nextByte();
    try std.testing.expectEqual(@as(?u8, null), solution.peekByte());
}

test "nextDigit reads digits and then null" {
    solution.start("09");
    try std.testing.expectEqual(@as(?u4, 0), try solution.nextDigit());
    try std.testing.expectEqual(@as(?u4, 9), try solution.nextDigit());
    try std.testing.expectEqual(@as(?u4, null), try solution.nextDigit());
}

test "nextDigit reports a non-digit without advancing" {
    solution.start("1a");
    try std.testing.expectEqual(@as(?u4, 1), try solution.nextDigit());
    try std.testing.expectError(error.InvalidCharacter, solution.nextDigit());
    try std.testing.expectEqual(@as(usize, 1), solution.position);
    try std.testing.expectEqual(@as(?u8, 'a'), solution.nextByte());
}

test "sumDigits adds the remaining digits" {
    solution.start("1234");
    try std.testing.expectEqual(@as(u32, 10), try solution.sumDigits());
    try std.testing.expectEqual(@as(?u8, null), solution.peekByte());
}

test "sumDigits starts at the current position" {
    solution.start("9999");
    _ = solution.nextByte();
    try std.testing.expectEqual(@as(u32, 27), try solution.sumDigits());
}

test "sumDigits of empty input is 0" {
    solution.start("");
    try std.testing.expectEqual(@as(u32, 0), try solution.sumDigits());
}

test "sumDigits reports a non-digit" {
    solution.start("12x4");
    try std.testing.expectError(error.InvalidCharacter, solution.sumDigits());
    try std.testing.expectEqual(@as(usize, 2), solution.position);
}

test "countRemaining counts matching bytes" {
    solution.start("banana");
    try std.testing.expectEqual(@as(usize, 3), solution.countRemaining('a'));
    try std.testing.expectEqual(@as(?u8, null), solution.peekByte());
}

test "countRemaining starts at the current position" {
    solution.start("banana");
    _ = solution.nextByte();
    _ = solution.nextByte();
    try std.testing.expectEqual(@as(usize, 2), solution.countRemaining('n'));
    solution.start("banana");
    try std.testing.expectEqual(@as(usize, 0), solution.countRemaining('x'));
}

test "skipSpaces stops at the first other byte" {
    solution.start("   x y");
    try std.testing.expectEqual(@as(?u8, 'x'), solution.skipSpaces());
    try std.testing.expectEqual(@as(usize, 3), solution.position);
    try std.testing.expectEqual(@as(?u8, 'x'), solution.skipSpaces());
}

test "skipSpaces returns null when only spaces remain" {
    solution.start("   ");
    try std.testing.expectEqual(@as(?u8, null), solution.skipSpaces());
    try std.testing.expectEqual(@as(usize, 3), solution.position);
    solution.start("");
    try std.testing.expectEqual(@as(?u8, null), solution.skipSpaces());
}
