const std = @import("std");
const solution = @import("solution.zig");

test "validateHour accepts 0 to 23" {
    try std.testing.expectEqual(@as(u5, 0), try solution.validateHour(0));
    try std.testing.expectEqual(@as(u5, 23), try solution.validateHour(23));
}

test "validateHour rejects other values" {
    try std.testing.expectError(error.InvalidHour, solution.validateHour(24));
    try std.testing.expectError(error.InvalidHour, solution.validateHour(255));
}

test "validateMinute accepts 0 to 59" {
    try std.testing.expectEqual(@as(u6, 0), try solution.validateMinute(0));
    try std.testing.expectEqual(@as(u6, 59), try solution.validateMinute(59));
}

test "validateMinute rejects other values" {
    try std.testing.expectError(error.InvalidMinute, solution.validateMinute(60));
    try std.testing.expectError(error.InvalidMinute, solution.validateMinute(200));
}

test "minutesSinceMidnight converts valid times" {
    try std.testing.expectEqual(@as(u11, 0), try solution.minutesSinceMidnight(0, 0));
    try std.testing.expectEqual(@as(u11, 750), try solution.minutesSinceMidnight(12, 30));
    try std.testing.expectEqual(@as(u11, 1439), try solution.minutesSinceMidnight(23, 59));
}

test "minutesSinceMidnight reports each invalid part" {
    try std.testing.expectError(error.InvalidHour, solution.minutesSinceMidnight(24, 0));
    try std.testing.expectError(error.InvalidMinute, solution.minutesSinceMidnight(0, 60));
}

test "minutesSinceMidnight validates the hour first" {
    try std.testing.expectError(error.InvalidHour, solution.minutesSinceMidnight(99, 99));
}

test "durationMinutes measures same-day durations" {
    try std.testing.expectEqual(@as(u11, 90), try solution.durationMinutes(9, 0, 10, 30));
    try std.testing.expectEqual(@as(u11, 0), try solution.durationMinutes(14, 15, 14, 15));
    try std.testing.expectEqual(@as(u11, 1439), try solution.durationMinutes(0, 0, 23, 59));
}

test "durationMinutes reports an end before the start" {
    try std.testing.expectError(error.EndBeforeStart, solution.durationMinutes(10, 30, 9, 0));
    try std.testing.expectError(error.EndBeforeStart, solution.durationMinutes(10, 30, 10, 29));
}

test "durationMinutes reports invalid times" {
    try std.testing.expectError(error.InvalidHour, solution.durationMinutes(24, 0, 1, 0));
    try std.testing.expectError(error.InvalidMinute, solution.durationMinutes(1, 0, 2, 60));
}

test "durationMinutes validates the start time first" {
    try std.testing.expectError(error.InvalidMinute, solution.durationMinutes(1, 75, 30, 0));
}
