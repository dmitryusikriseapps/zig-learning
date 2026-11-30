const std = @import("std");
const solution = @import("solution.zig");

const sixty_four = "Aa1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa";
const sixty_five = sixty_four ++ "a";

test "checkLength accepts 8 to 64 bytes" {
    try solution.checkLength("abcdefgh");
    try solution.checkLength(sixty_four);
}

test "checkLength rejects short passwords" {
    try std.testing.expectError(error.TooShort, solution.checkLength(""));
    try std.testing.expectError(error.TooShort, solution.checkLength("abcdefg"));
}

test "checkLength rejects long passwords" {
    try std.testing.expectError(error.TooLong, solution.checkLength(sixty_five));
}

test "checkHasDigit finds a digit anywhere" {
    try solution.checkHasDigit("0abc");
    try solution.checkHasDigit("abc9");
}

test "checkHasDigit rejects passwords without digits" {
    try std.testing.expectError(error.MissingDigit, solution.checkHasDigit("abcdefgh"));
    try std.testing.expectError(error.MissingDigit, solution.checkHasDigit(""));
}

test "checkHasUppercase finds an uppercase letter anywhere" {
    try solution.checkHasUppercase("Abc");
    try solution.checkHasUppercase("abZ");
}

test "checkHasUppercase rejects passwords without uppercase letters" {
    try std.testing.expectError(error.MissingUppercase, solution.checkHasUppercase("abc123@["));
}

test "checkNoSpaces accepts passwords without spaces" {
    try solution.checkNoSpaces("Secret123");
    try solution.checkNoSpaces("");
}

test "checkNoSpaces rejects passwords with spaces" {
    try std.testing.expectError(error.ContainsSpace, solution.checkNoSpaces("Secret 123"));
    try std.testing.expectError(error.ContainsSpace, solution.checkNoSpaces(" "));
}

test "validatePassword accepts a strong password" {
    try solution.validatePassword("Secret123");
}

test "validatePassword returns the first failing check" {
    try std.testing.expectError(error.TooShort, solution.validatePassword("a b"));
    try std.testing.expectError(error.MissingDigit, solution.validatePassword("secret password"));
    try std.testing.expectError(error.MissingUppercase, solution.validatePassword("secret 123"));
    try std.testing.expectError(error.ContainsSpace, solution.validatePassword("Secret 123"));
    try std.testing.expectError(error.TooLong, solution.validatePassword(sixty_five));
}

test "countFailures counts failing checks" {
    try std.testing.expectEqual(@as(u3, 0), solution.countFailures("Secret123"));
    try std.testing.expectEqual(@as(u3, 1), solution.countFailures("Secret 123"));
    try std.testing.expectEqual(@as(u3, 2), solution.countFailures("secretpassword"));
    try std.testing.expectEqual(@as(u3, 3), solution.countFailures("secret password"));
}

test "countFailures counts all four failures" {
    try std.testing.expectEqual(@as(u3, 4), solution.countFailures("a b"));
}
