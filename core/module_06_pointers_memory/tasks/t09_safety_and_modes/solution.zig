const std = @import("std");

/// Returns the optimization mode the code is compiled with.
pub fn currentMode() std.lang.Optimize {
    @panic("TODO");
}

/// Returns whether the current optimization mode enables runtime safety checks.
pub fn safetyEnabled() bool {
    @panic("TODO");
}

/// Returns `"Debug"`, `"ReleaseSafe"`, `"ReleaseFast"` or `"ReleaseSmall"`.
pub fn modeName(mode: std.lang.Optimize) []const u8 {
    _ = mode;
    @panic("TODO");
}

/// Returns `items[index]`, or `null` when `index` is out of bounds.
pub fn checkedIndex(items: []const u8, index: usize) ?u8 {
    _ = items;
    _ = index;
    @panic("TODO");
}

/// Returns `value` as `u8`, or `null` when it does not fit.
pub fn checkedNarrow(value: i64) ?u8 {
    _ = value;
    @panic("TODO");
}

/// Returns `a / b` rounded toward zero, or `null` when `b == 0` or the result does not fit in `i32`.
pub fn checkedDivide(a: i32, b: i32) ?i32 {
    _ = a;
    _ = b;
    @panic("TODO");
}
