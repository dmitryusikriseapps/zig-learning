const std = @import("std");
const solution = @import("solution.zig");

test "romanDigitValue of Roman digits" {
    try std.testing.expectEqual(@as(u16, 1), solution.romanDigitValue('I'));
    try std.testing.expectEqual(@as(u16, 5), solution.romanDigitValue('V'));
    try std.testing.expectEqual(@as(u16, 10), solution.romanDigitValue('X'));
    try std.testing.expectEqual(@as(u16, 50), solution.romanDigitValue('L'));
    try std.testing.expectEqual(@as(u16, 100), solution.romanDigitValue('C'));
    try std.testing.expectEqual(@as(u16, 500), solution.romanDigitValue('D'));
    try std.testing.expectEqual(@as(u16, 1000), solution.romanDigitValue('M'));
}

test "romanDigitValue of other bytes" {
    try std.testing.expectEqual(@as(u16, 0), solution.romanDigitValue('i'));
    try std.testing.expectEqual(@as(u16, 0), solution.romanDigitValue('A'));
    try std.testing.expectEqual(@as(u16, 0), solution.romanDigitValue('0'));
    try std.testing.expectEqual(@as(u16, 0), solution.romanDigitValue(' '));
}

test "romanToInt of additive numerals" {
    try std.testing.expectEqual(@as(u16, 1), solution.romanToInt("I"));
    try std.testing.expectEqual(@as(u16, 3), solution.romanToInt("III"));
    try std.testing.expectEqual(@as(u16, 3888), solution.romanToInt("MMMDCCCLXXXVIII"));
}

test "romanToInt of subtractive numerals" {
    try std.testing.expectEqual(@as(u16, 4), solution.romanToInt("IV"));
    try std.testing.expectEqual(@as(u16, 9), solution.romanToInt("IX"));
    try std.testing.expectEqual(@as(u16, 42), solution.romanToInt("XLII"));
    try std.testing.expectEqual(@as(u16, 90), solution.romanToInt("XC"));
    try std.testing.expectEqual(@as(u16, 400), solution.romanToInt("CD"));
    try std.testing.expectEqual(@as(u16, 1994), solution.romanToInt("MCMXCIV"));
    try std.testing.expectEqual(@as(u16, 3999), solution.romanToInt("MMMCMXCIX"));
}

test "romanLength of single places" {
    try std.testing.expectEqual(@as(usize, 1), solution.romanLength(1));
    try std.testing.expectEqual(@as(usize, 2), solution.romanLength(4));
    try std.testing.expectEqual(@as(usize, 1), solution.romanLength(5));
    try std.testing.expectEqual(@as(usize, 4), solution.romanLength(8));
    try std.testing.expectEqual(@as(usize, 2), solution.romanLength(9));
    try std.testing.expectEqual(@as(usize, 1), solution.romanLength(1000));
}

test "romanLength of mixed places" {
    try std.testing.expectEqual(@as(usize, 7), solution.romanLength(1994));
    try std.testing.expectEqual(@as(usize, 9), solution.romanLength(3999));
    try std.testing.expectEqual(@as(usize, 15), solution.romanLength(3888));
}

// test "isCanonicalRoman accepts canonical numerals" {
//     try std.testing.expect(solution.isCanonicalRoman("I"));
//     try std.testing.expect(solution.isCanonicalRoman("IV"));
//     try std.testing.expect(solution.isCanonicalRoman("XLII"));
//     try std.testing.expect(solution.isCanonicalRoman("MCMXCIV"));
//     try std.testing.expect(solution.isCanonicalRoman("MMMCMXCIX"));
//     try std.testing.expect(solution.isCanonicalRoman("MMMDCCCLXXXVIII"));
// }

// test "isCanonicalRoman rejects empty and foreign text" {
//     try std.testing.expect(!solution.isCanonicalRoman(""));
//     try std.testing.expect(!solution.isCanonicalRoman("iv"));
//     try std.testing.expect(!solution.isCanonicalRoman("A"));
//     try std.testing.expect(!solution.isCanonicalRoman("X I"));
// }
// 
// test "isCanonicalRoman rejects non-canonical forms" {
//     try std.testing.expect(!solution.isCanonicalRoman("IIII"));
//     try std.testing.expect(!solution.isCanonicalRoman("IC"));
//     try std.testing.expect(!solution.isCanonicalRoman("VX"));
//     try std.testing.expect(!solution.isCanonicalRoman("VV"));
//     try std.testing.expect(!solution.isCanonicalRoman("IIV"));
//     try std.testing.expect(!solution.isCanonicalRoman("XLIIX"));
//     try std.testing.expect(!solution.isCanonicalRoman("MCMC"));
//     try std.testing.expect(!solution.isCanonicalRoman("IVX"));
// }
// 
// test "isCanonicalRoman rejects values above 3999" {
//     try std.testing.expect(!solution.isCanonicalRoman("MMMM"));
//     try std.testing.expect(!solution.isCanonicalRoman("MMMMCMXCIX"));
// }
