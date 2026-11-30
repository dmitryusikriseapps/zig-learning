const std = @import("std");
const solution = @import("solution.zig");
const AppError = solution.AppError;

test "exitCode maps network errors" {
    try std.testing.expectEqual(@as(u8, 10), solution.exitCode(error.Timeout));
    try std.testing.expectEqual(@as(u8, 11), solution.exitCode(error.ConnectionRefused));
    try std.testing.expectEqual(@as(u8, 12), solution.exitCode(error.HostUnreachable));
}

test "exitCode maps fatal errors" {
    try std.testing.expectEqual(@as(u8, 20), solution.exitCode(error.FileNotFound));
    try std.testing.expectEqual(@as(u8, 21), solution.exitCode(error.AccessDenied));
    try std.testing.expectEqual(@as(u8, 30), solution.exitCode(error.OutOfMemory));
}

test "isRetryable accepts transient errors" {
    try std.testing.expect(solution.isRetryable(error.Timeout));
    try std.testing.expect(solution.isRetryable(error.ConnectionRefused));
}

test "isRetryable rejects permanent errors" {
    try std.testing.expect(!solution.isRetryable(error.HostUnreachable));
    try std.testing.expect(!solution.isRetryable(error.FileNotFound));
    try std.testing.expect(!solution.isRetryable(error.AccessDenied));
    try std.testing.expect(!solution.isRetryable(error.OutOfMemory));
}

test "codeOf returns 0 on success" {
    const ok: AppError!void = {};
    try std.testing.expectEqual(@as(u8, 0), solution.codeOf(ok));
}

test "codeOf returns the exit code of an error" {
    try std.testing.expectEqual(@as(u8, 12), solution.codeOf(error.HostUnreachable));
    try std.testing.expectEqual(@as(u8, 30), solution.codeOf(error.OutOfMemory));
}

test "recover passes payloads through" {
    try std.testing.expectEqual(@as(u32, 42), try solution.recover(42));
}

test "recover turns network errors into 0" {
    try std.testing.expectEqual(@as(u32, 0), try solution.recover(error.Timeout));
    try std.testing.expectEqual(@as(u32, 0), try solution.recover(error.ConnectionRefused));
    try std.testing.expectEqual(@as(u32, 0), try solution.recover(error.HostUnreachable));
}

test "recover propagates fatal errors" {
    try std.testing.expectError(error.FileNotFound, solution.recover(error.FileNotFound));
    try std.testing.expectError(error.AccessDenied, solution.recover(error.AccessDenied));
    try std.testing.expectError(error.OutOfMemory, solution.recover(error.OutOfMemory));
}

test "firstError returns null when both succeed" {
    const ok: AppError!void = {};
    try std.testing.expectEqual(@as(?AppError, null), solution.firstError(ok, ok));
}

test "firstError prefers the first error" {
    const ok: AppError!void = {};
    try std.testing.expectEqual(@as(?AppError, error.Timeout), solution.firstError(error.Timeout, error.AccessDenied));
    try std.testing.expectEqual(@as(?AppError, error.Timeout), solution.firstError(error.Timeout, ok));
    try std.testing.expectEqual(@as(?AppError, error.AccessDenied), solution.firstError(ok, error.AccessDenied));
}
