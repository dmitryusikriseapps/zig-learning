const std = @import("std");
const Allocator = std.mem.Allocator;

/// Returns a caller-owned slice of the even numbers of `values`, in order.
pub fn evens(gpa: Allocator, values: []const i32) Allocator.Error![]i32 {
    _ = gpa;
    _ = values;
    @panic("TODO");
}

/// Appends the decimal ASCII digits of `number` to `list`; leaves `list` unchanged on failure.
pub fn appendDigits(gpa: Allocator, list: *std.ArrayList(u8), number: u32) Allocator.Error!void {
    _ = gpa;
    _ = list;
    _ = number;
    @panic("TODO");
}

/// Removes every item equal to `value`, keeping the order of the others, and returns the number removed.
pub fn removeAll(list: *std.ArrayList(i32), value: i32) usize {
    _ = list;
    _ = value;
    @panic("TODO");
}

/// Removes up to `count` items from the end of `list` and returns their sum.
pub fn popSum(list: *std.ArrayList(i32), count: usize) i64 {
    _ = list;
    _ = count;
    @panic("TODO");
}
