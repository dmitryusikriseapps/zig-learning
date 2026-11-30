const std = @import("std");
const builtin = @import("builtin");
const solution = @import("solution.zig");

test "currentMode matches the compiled mode" {
    try std.testing.expectEqual(builtin.mode, solution.currentMode());
}

test "safetyEnabled matches the compiled mode" {
    const expected = switch (builtin.mode) {
        .debug, .safe => true,
        .fast, .small => false,
    };
    try std.testing.expectEqual(expected, solution.safetyEnabled());
}

test "modeName names every mode" {
    try std.testing.expectEqualStrings("Debug", solution.modeName(.debug));
    try std.testing.expectEqualStrings("ReleaseSafe", solution.modeName(.safe));
    try std.testing.expectEqualStrings("ReleaseFast", solution.modeName(.fast));
    try std.testing.expectEqualStrings("ReleaseSmall", solution.modeName(.small));
}

test "checkedIndex returns elements in bounds" {
    const items = [_]u8{ 10, 20, 30 };
    try std.testing.expectEqual(@as(?u8, 10), solution.checkedIndex(&items, 0));
    try std.testing.expectEqual(@as(?u8, 30), solution.checkedIndex(&items, 2));
}

test "checkedIndex returns null out of bounds" {
    const items = [_]u8{ 10, 20, 30 };
    try std.testing.expectEqual(@as(?u8, null), solution.checkedIndex(&items, 3));
    try std.testing.expectEqual(@as(?u8, null), solution.checkedIndex(&items, std.math.maxInt(usize)));
    try std.testing.expectEqual(@as(?u8, null), solution.checkedIndex(&.{}, 0));
}

test "checkedNarrow keeps values that fit" {
    try std.testing.expectEqual(@as(?u8, 0), solution.checkedNarrow(0));
    try std.testing.expectEqual(@as(?u8, 255), solution.checkedNarrow(255));
}

test "checkedNarrow rejects values that do not fit" {
    try std.testing.expectEqual(@as(?u8, null), solution.checkedNarrow(256));
    try std.testing.expectEqual(@as(?u8, null), solution.checkedNarrow(-1));
    try std.testing.expectEqual(@as(?u8, null), solution.checkedNarrow(std.math.minInt(i64)));
}

test "checkedDivide divides valid operands" {
    try std.testing.expectEqual(@as(?i32, 3), solution.checkedDivide(7, 2));
    try std.testing.expectEqual(@as(?i32, -3), solution.checkedDivide(-7, 2));
    try std.testing.expectEqual(@as(?i32, std.math.minInt(i32)), solution.checkedDivide(std.math.minInt(i32), 1));
}

test "checkedDivide rejects division by zero and overflow" {
    try std.testing.expectEqual(@as(?i32, null), solution.checkedDivide(1, 0));
    try std.testing.expectEqual(@as(?i32, null), solution.checkedDivide(0, 0));
    try std.testing.expectEqual(@as(?i32, null), solution.checkedDivide(std.math.minInt(i32), -1));
}
