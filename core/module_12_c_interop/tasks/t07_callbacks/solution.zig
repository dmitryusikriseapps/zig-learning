const std = @import("std");
const Allocator = std.mem.Allocator;

/// Returns the sum of `values`, added up by a callback that C calls.
pub fn sum(values: []const c_int) i64 {
    _ = values;
    @panic("TODO");
}

/// Returns the number of values greater than `threshold`, counted by C with a Zig predicate.
pub fn countAbove(values: []const c_int, threshold: c_int) usize {
    _ = values;
    _ = threshold;
    @panic("TODO");
}

/// Returns the number of values in `lo...hi`, counted by C with a Zig predicate.
pub fn countInRange(values: []const c_int, lo: c_int, hi: c_int) usize {
    _ = values;
    _ = lo;
    _ = hi;
    @panic("TODO");
}

/// Sorts `values` from largest to smallest with C and a Zig comparison function.
pub fn sortDescending(values: []c_int) void {
    _ = values;
    @panic("TODO");
}

/// Returns a caller-owned slice of the even values in order, collected by a callback that C calls.
pub fn collectEven(gpa: Allocator, values: []const c_int) Allocator.Error![]c_int {
    _ = gpa;
    _ = values;
    @panic("TODO");
}
