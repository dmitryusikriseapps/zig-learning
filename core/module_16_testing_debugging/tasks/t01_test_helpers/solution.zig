const std = @import("std");

/// Compares `expected` and `actual` deeply; on the first difference writes its path to `out` and returns `error.TestExpectedEqual`.
pub fn expectEqualDeep(
    out: *std.Io.Writer,
    expected: anytype,
    actual: @TypeOf(expected),
) error{ TestExpectedEqual, WriteFailed }!void {
    _ = out;
    _ = actual;
    @panic("TODO");
}

/// Returns `error.TestExpectedApproxEqAbs` and writes a message when `actual` is farther than `tolerance` from `expected`.
pub fn expectApproxEqAbs(
    out: *std.Io.Writer,
    expected: f64,
    actual: f64,
    tolerance: f64,
) error{ TestExpectedApproxEqAbs, WriteFailed }!void {
    _ = out;
    _ = expected;
    _ = actual;
    _ = tolerance;
    @panic("TODO");
}

/// Returns `error.TestExpectedApproxEqRel` and writes a message when `actual` is not within relative `tolerance` of `expected`.
pub fn expectApproxEqRel(
    out: *std.Io.Writer,
    expected: f64,
    actual: f64,
    tolerance: f64,
) error{ TestExpectedApproxEqRel, WriteFailed }!void {
    _ = out;
    _ = expected;
    _ = actual;
    _ = tolerance;
    @panic("TODO");
}

/// Returns `error.TestExpectedEqual` and writes where the slices first differ when they are not equal.
pub fn expectEqualSlices(
    out: *std.Io.Writer,
    comptime T: type,
    expected: []const T,
    actual: []const T,
) error{ TestExpectedEqual, WriteFailed }!void {
    _ = out;
    _ = expected;
    _ = actual;
    @panic("TODO");
}

/// Returns `error.TestExpectedStartsWith` and writes a message when `actual` does not start with `prefix`.
pub fn expectStringStartsWith(
    out: *std.Io.Writer,
    actual: []const u8,
    prefix: []const u8,
) error{ TestExpectedStartsWith, WriteFailed }!void {
    _ = out;
    _ = actual;
    _ = prefix;
    @panic("TODO");
}

/// Returns an error and writes a message when `actual_error_union` is not `expected_error`.
pub fn expectError(
    out: *std.Io.Writer,
    expected_error: anyerror,
    actual_error_union: anytype,
) error{ TestExpectedError, TestUnexpectedError, WriteFailed }!void {
    _ = out;
    _ = &expected_error;
    _ = &actual_error_union;
    @panic("TODO");
}
