const std = @import("std");
const solution = @import("solution.zig");

test "readSensor converts valid raw values" {
    try std.testing.expectEqual(@as(i16, -1000), try solution.readSensor(0));
    try std.testing.expectEqual(@as(i16, 0), try solution.readSensor(1000));
    try std.testing.expectEqual(@as(i16, 3000), try solution.readSensor(4000));
}

test "readSensor reports a disconnected sensor" {
    try std.testing.expectError(error.Disconnected, solution.readSensor(0xFFFF));
}

test "readSensor reports out-of-range values" {
    try std.testing.expectError(error.OutOfRange, solution.readSensor(4001));
    try std.testing.expectError(error.OutOfRange, solution.readSensor(0xFFFE));
}

test "readingOrZero passes valid readings through" {
    try std.testing.expectEqual(@as(i16, 250), solution.readingOrZero(1250));
}

test "readingOrZero returns 0 on errors" {
    try std.testing.expectEqual(@as(i16, 0), solution.readingOrZero(0xFFFF));
    try std.testing.expectEqual(@as(i16, 0), solution.readingOrZero(5000));
}

test "readingOr passes valid readings through" {
    try std.testing.expectEqual(@as(i16, -1000), solution.readingOr(0, 77));
}

test "readingOr returns the fallback on errors" {
    try std.testing.expectEqual(@as(i16, 77), solution.readingOr(0xFFFF, 77));
    try std.testing.expectEqual(@as(i16, -5), solution.readingOr(4001, -5));
}

test "readingOrNull passes valid readings through" {
    try std.testing.expectEqual(@as(?i16, 3000), solution.readingOrNull(4000));
}

test "readingOrNull returns null on errors" {
    try std.testing.expectEqual(@as(?i16, null), solution.readingOrNull(0xFFFF));
    try std.testing.expectEqual(@as(?i16, null), solution.readingOrNull(4001));
}

test "readingClamped passes valid readings through" {
    try std.testing.expectEqual(@as(i16, 1), solution.readingClamped(1001));
}

test "readingClamped maps each error to a limit" {
    try std.testing.expectEqual(@as(i16, 3000), solution.readingClamped(9000));
    try std.testing.expectEqual(@as(i16, -1000), solution.readingClamped(0xFFFF));
}

test "readingAssumeValid returns valid readings" {
    try std.testing.expectEqual(@as(i16, 0), solution.readingAssumeValid(1000));
    try std.testing.expectEqual(@as(i16, 3000), solution.readingAssumeValid(4000));
}
