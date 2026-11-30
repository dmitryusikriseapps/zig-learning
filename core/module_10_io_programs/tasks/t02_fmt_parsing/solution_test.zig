const std = @import("std");
const solution = @import("solution.zig");

test "parsePort parses valid ports" {
    try std.testing.expectEqual(@as(u16, 1), try solution.parsePort("1"));
    try std.testing.expectEqual(@as(u16, 8080), try solution.parsePort("8080"));
    try std.testing.expectEqual(@as(u16, 65_535), try solution.parsePort("65535"));
}

test "parsePort rejects port zero" {
    try std.testing.expectError(error.ReservedPort, solution.parsePort("0"));
}

test "parsePort rejects ports above 65535" {
    try std.testing.expectError(error.Overflow, solution.parsePort("65536"));
}

test "parsePort rejects invalid characters" {
    try std.testing.expectError(error.InvalidCharacter, solution.parsePort(""));
    try std.testing.expectError(error.InvalidCharacter, solution.parsePort("80a"));
    try std.testing.expectError(error.InvalidCharacter, solution.parsePort(" 80"));
}

test "parseHexColor parses colors" {
    try std.testing.expectEqual(@as(u24, 0xFF8800), try solution.parseHexColor("#FF8800"));
    try std.testing.expectEqual(@as(u24, 0x0a0b0c), try solution.parseHexColor("#0a0b0c"));
    try std.testing.expectEqual(@as(u24, 0), try solution.parseHexColor("#000000"));
    try std.testing.expectEqual(@as(u24, 0xFFFFFF), try solution.parseHexColor("#ffffff"));
}

test "parseHexColor rejects malformed text" {
    try std.testing.expectError(error.InvalidFormat, solution.parseHexColor("FF8800"));
    try std.testing.expectError(error.InvalidFormat, solution.parseHexColor("#FF880"));
    try std.testing.expectError(error.InvalidFormat, solution.parseHexColor("#FF88000"));
    try std.testing.expectError(error.InvalidFormat, solution.parseHexColor("xFF8800"));
    try std.testing.expectError(error.InvalidFormat, solution.parseHexColor(""));
}

test "parseHexColor rejects non-hex digits" {
    try std.testing.expectError(error.InvalidCharacter, solution.parseHexColor("#GG8800"));
}

test "parseTemperature parses Celsius" {
    try std.testing.expectApproxEqAbs(@as(f64, 21.5), try solution.parseTemperature("21.5C"), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, -3), try solution.parseTemperature("-3C"), 1e-9);
}

test "parseTemperature converts Fahrenheit" {
    try std.testing.expectApproxEqAbs(@as(f64, 37), try solution.parseTemperature("98.6F"), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, -40), try solution.parseTemperature("-40F"), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 0), try solution.parseTemperature("32F"), 1e-9);
}

test "parseTemperature requires a unit" {
    try std.testing.expectError(error.MissingUnit, solution.parseTemperature("21.5"));
    try std.testing.expectError(error.MissingUnit, solution.parseTemperature("21.5K"));
    try std.testing.expectError(error.MissingUnit, solution.parseTemperature(""));
}

test "parseTemperature rejects invalid numbers" {
    try std.testing.expectError(error.InvalidCharacter, solution.parseTemperature("C"));
    try std.testing.expectError(error.InvalidCharacter, solution.parseTemperature("warmC"));
}

test "formatDuration pads minutes and seconds" {
    var buffer: [32]u8 = undefined;
    try std.testing.expectEqualStrings("1h 02m 03s", try solution.formatDuration(&buffer, 3723));
    try std.testing.expectEqualStrings("0h 00m 00s", try solution.formatDuration(&buffer, 0));
    try std.testing.expectEqualStrings("0h 59m 59s", try solution.formatDuration(&buffer, 3599));
    try std.testing.expectEqualStrings("100h 00m 00s", try solution.formatDuration(&buffer, 360_000));
}

test "formatDuration fails when the buffer is too small" {
    var buffer: [9]u8 = undefined;
    try std.testing.expectError(error.NoSpaceLeft, solution.formatDuration(&buffer, 3723));
}

test "formatPercent rounds to one decimal digit" {
    var buffer: [32]u8 = undefined;
    try std.testing.expectEqualStrings("42.9%", try solution.formatPercent(&buffer, 3, 7));
    try std.testing.expectEqualStrings("12.5%", try solution.formatPercent(&buffer, 1, 8));
    try std.testing.expectEqualStrings("100.0%", try solution.formatPercent(&buffer, 5, 5));
    try std.testing.expectEqualStrings("0.0%", try solution.formatPercent(&buffer, 0, 5));
    try std.testing.expectEqualStrings("150.0%", try solution.formatPercent(&buffer, 3, 2));
}

test "formatPercent rejects a zero whole" {
    var buffer: [32]u8 = undefined;
    try std.testing.expectError(error.DivisionByZero, solution.formatPercent(&buffer, 1, 0));
}

test "formatPercent fails when the buffer is too small" {
    var buffer: [4]u8 = undefined;
    try std.testing.expectError(error.NoSpaceLeft, solution.formatPercent(&buffer, 3, 7));
}
