const std = @import("std");
const solution = @import("solution.zig");

test "letterGrade at range boundaries" {
    try std.testing.expectEqual(@as(u8, 'A'), solution.letterGrade(100));
    try std.testing.expectEqual(@as(u8, 'A'), solution.letterGrade(90));
    try std.testing.expectEqual(@as(u8, 'B'), solution.letterGrade(89));
    try std.testing.expectEqual(@as(u8, 'B'), solution.letterGrade(80));
    try std.testing.expectEqual(@as(u8, 'C'), solution.letterGrade(79));
    try std.testing.expectEqual(@as(u8, 'C'), solution.letterGrade(70));
    try std.testing.expectEqual(@as(u8, 'D'), solution.letterGrade(69));
    try std.testing.expectEqual(@as(u8, 'D'), solution.letterGrade(60));
    try std.testing.expectEqual(@as(u8, 'F'), solution.letterGrade(59));
    try std.testing.expectEqual(@as(u8, 'F'), solution.letterGrade(0));
}

test "letterGrade above 100" {
    try std.testing.expectEqual(@as(u8, '?'), solution.letterGrade(101));
    try std.testing.expectEqual(@as(u8, '?'), solution.letterGrade(127));
}

test "charClass for digits and letters" {
    try std.testing.expectEqual(@as(u8, 'd'), solution.charClass('0'));
    try std.testing.expectEqual(@as(u8, 'd'), solution.charClass('9'));
    try std.testing.expectEqual(@as(u8, 'l'), solution.charClass('a'));
    try std.testing.expectEqual(@as(u8, 'l'), solution.charClass('z'));
    try std.testing.expectEqual(@as(u8, 'u'), solution.charClass('A'));
    try std.testing.expectEqual(@as(u8, 'u'), solution.charClass('Z'));
}

test "charClass for whitespace" {
    try std.testing.expectEqual(@as(u8, 's'), solution.charClass(' '));
    try std.testing.expectEqual(@as(u8, 's'), solution.charClass('\t'));
    try std.testing.expectEqual(@as(u8, 's'), solution.charClass('\n'));
    try std.testing.expectEqual(@as(u8, 's'), solution.charClass('\r'));
}

test "charClass for bytes next to the ranges" {
    try std.testing.expectEqual(@as(u8, 'o'), solution.charClass('/'));
    try std.testing.expectEqual(@as(u8, 'o'), solution.charClass(':'));
    try std.testing.expectEqual(@as(u8, 'o'), solution.charClass('@'));
    try std.testing.expectEqual(@as(u8, 'o'), solution.charClass('['));
    try std.testing.expectEqual(@as(u8, 'o'), solution.charClass('`'));
    try std.testing.expectEqual(@as(u8, 'o'), solution.charClass('{'));
    try std.testing.expectEqual(@as(u8, 'o'), solution.charClass(0));
    try std.testing.expectEqual(@as(u8, 'o'), solution.charClass(255));
}

test "daysInMonth for 31- and 30-day months" {
    try std.testing.expectEqual(@as(u5, 31), solution.daysInMonth(1, false));
    try std.testing.expectEqual(@as(u5, 30), solution.daysInMonth(4, false));
    try std.testing.expectEqual(@as(u5, 31), solution.daysInMonth(7, true));
    try std.testing.expectEqual(@as(u5, 31), solution.daysInMonth(8, false));
    try std.testing.expectEqual(@as(u5, 30), solution.daysInMonth(9, false));
    try std.testing.expectEqual(@as(u5, 30), solution.daysInMonth(11, true));
    try std.testing.expectEqual(@as(u5, 31), solution.daysInMonth(12, false));
}

test "daysInMonth for February" {
    try std.testing.expectEqual(@as(u5, 28), solution.daysInMonth(2, false));
    try std.testing.expectEqual(@as(u5, 29), solution.daysInMonth(2, true));
}

test "daysInMonth for invalid months" {
    try std.testing.expectEqual(@as(u5, 0), solution.daysInMonth(0, false));
    try std.testing.expectEqual(@as(u5, 0), solution.daysInMonth(13, false));
    try std.testing.expectEqual(@as(u5, 0), solution.daysInMonth(15, true));
}

test "isVowel accepts vowels in both cases" {
    try std.testing.expect(solution.isVowel('a'));
    try std.testing.expect(solution.isVowel('E'));
    try std.testing.expect(solution.isVowel('i'));
    try std.testing.expect(solution.isVowel('O'));
    try std.testing.expect(solution.isVowel('u'));
}

test "isVowel rejects other bytes" {
    try std.testing.expect(!solution.isVowel('y'));
    try std.testing.expect(!solution.isVowel('b'));
    try std.testing.expect(!solution.isVowel('Z'));
    try std.testing.expect(!solution.isVowel('1'));
}
