const std = @import("std");
const solution = @import("solution.zig");

const max_i32: i32 = 2_147_483_647;
const min_i32: i32 = -2_147_483_648;

test "checkedAdd adds within range" {
    try std.testing.expectEqual(@as(i32, 5), try solution.checkedAdd(2, 3));
    try std.testing.expectEqual(@as(i32, -1), try solution.checkedAdd(max_i32, min_i32));
    try std.testing.expectEqual(max_i32, try solution.checkedAdd(max_i32, 0));
}

test "checkedAdd reports overflow" {
    try std.testing.expectError(error.Overflow, solution.checkedAdd(max_i32, 1));
    try std.testing.expectError(error.Overflow, solution.checkedAdd(min_i32, -1));
}

test "checkedSub subtracts within range" {
    try std.testing.expectEqual(@as(i32, -1), try solution.checkedSub(2, 3));
    try std.testing.expectEqual(min_i32, try solution.checkedSub(-1, max_i32));
}

test "checkedSub reports overflow" {
    try std.testing.expectError(error.Overflow, solution.checkedSub(min_i32, 1));
    try std.testing.expectError(error.Overflow, solution.checkedSub(0, min_i32));
}

test "checkedMul multiplies within range" {
    try std.testing.expectEqual(@as(i32, -42), try solution.checkedMul(6, -7));
    try std.testing.expectEqual(min_i32, try solution.checkedMul(-65_536, 32_768));
    try std.testing.expectEqual(@as(i32, 0), try solution.checkedMul(min_i32, 0));
}

test "checkedMul reports overflow" {
    try std.testing.expectError(error.Overflow, solution.checkedMul(65_536, 32_768));
    try std.testing.expectError(error.Overflow, solution.checkedMul(min_i32, -1));
}

test "checkedDiv rounds toward zero" {
    try std.testing.expectEqual(@as(i32, 3), try solution.checkedDiv(7, 2));
    try std.testing.expectEqual(@as(i32, -3), try solution.checkedDiv(-7, 2));
    try std.testing.expectEqual(min_i32, try solution.checkedDiv(min_i32, 1));
}

test "checkedDiv reports division by zero" {
    try std.testing.expectError(error.DivisionByZero, solution.checkedDiv(1, 0));
    try std.testing.expectError(error.DivisionByZero, solution.checkedDiv(0, 0));
}

test "checkedDiv reports overflow" {
    try std.testing.expectError(error.Overflow, solution.checkedDiv(min_i32, -1));
}

test "checkedPow raises to a power" {
    try std.testing.expectEqual(@as(i32, 1024), try solution.checkedPow(2, 10));
    try std.testing.expectEqual(@as(i32, -27), try solution.checkedPow(-3, 3));
    try std.testing.expectEqual(@as(i32, 1_073_741_824), try solution.checkedPow(2, 30));
    try std.testing.expectEqual(min_i32, try solution.checkedPow(-2, 31));
}

test "checkedPow with exponent 0 or 1" {
    try std.testing.expectEqual(@as(i32, 1), try solution.checkedPow(0, 0));
    try std.testing.expectEqual(@as(i32, 1), try solution.checkedPow(min_i32, 0));
    try std.testing.expectEqual(min_i32, try solution.checkedPow(min_i32, 1));
}

test "checkedPow reports overflow" {
    try std.testing.expectError(error.Overflow, solution.checkedPow(2, 31));
    try std.testing.expectError(error.Overflow, solution.checkedPow(10, 10));
    try std.testing.expectError(error.Overflow, solution.checkedPow(3, 1000));
}
