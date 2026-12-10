const std = @import("std");

/// Writes `error.<name> (code <n>)` for `err`.
pub fn describe(err: anyerror, out: *std.Io.Writer) std.Io.Writer.Error!void {
    _ = &err;
    _ = out;
    @panic("TODO");
}

/// Returns `err` as a member of the error set `E`, or `null` when `E` does not contain it.
pub fn narrow(comptime E: type, err: anyerror) ?E {
    _ = &err;
    @panic("TODO");
}

/// Returns the member of `E` whose code is `code`, or `null` when there is none.
pub fn fromCode(comptime E: type, code: u16) ?E {
    _ = code;
    @panic("TODO");
}

/// Returns how many entries the error return trace gained while `func` failed, or `null` when it succeeded or traces are disabled.
pub fn traceDepth(func: *const fn () anyerror!void) ?usize {
    _ = func;
    @panic("TODO");
}

/// Writes the error return trace of a failing call of `func` and returns `true`; returns `false` without writing when it succeeded or traces are disabled.
pub fn writeTrace(func: *const fn () anyerror!void, out: *std.Io.Writer) std.Io.Writer.Error!bool {
    _ = func;
    _ = out;
    @panic("TODO");
}
