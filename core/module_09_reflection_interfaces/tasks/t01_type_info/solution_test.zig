const std = @import("std");
const solution = @import("solution.zig");

test "kindOf classifies numeric types" {
    try std.testing.expectEqual(solution.Kind.int, solution.kindOf(u8));
    try std.testing.expectEqual(solution.Kind.int, solution.kindOf(i37));
    try std.testing.expectEqual(solution.Kind.float, solution.kindOf(f64));
}

test "kindOf classifies pointers, arrays and optionals" {
    try std.testing.expectEqual(solution.Kind.pointer, solution.kindOf(*u8));
    try std.testing.expectEqual(solution.Kind.pointer, solution.kindOf([]const u8));
    try std.testing.expectEqual(solution.Kind.array, solution.kindOf([4]u8));
    try std.testing.expectEqual(solution.Kind.optional, solution.kindOf(?*u8));
    try std.testing.expectEqual(solution.Kind.@"struct", solution.kindOf(struct { a: u8 }));
}

test "kindOf falls back to other" {
    try std.testing.expectEqual(solution.Kind.other, solution.kindOf(bool));
    try std.testing.expectEqual(solution.Kind.other, solution.kindOf(void));
    try std.testing.expectEqual(solution.Kind.other, solution.kindOf(comptime_int));
    try std.testing.expectEqual(solution.Kind.other, solution.kindOf(enum { a }));
}

test "bitsOf reads integer and float widths" {
    try std.testing.expectEqual(@as(u16, 7), solution.bitsOf(u7));
    try std.testing.expectEqual(@as(u16, 64), solution.bitsOf(i64));
    try std.testing.expectEqual(@as(u16, 16), solution.bitsOf(f16));
    try std.testing.expectEqual(@as(u16, 128), solution.bitsOf(f128));
}

test "bitsOf returns 0 for other types" {
    try std.testing.expectEqual(@as(u16, 0), solution.bitsOf(bool));
    try std.testing.expectEqual(@as(u16, 0), solution.bitsOf([4]u8));
}

test "isSigned reads signedness" {
    try std.testing.expect(solution.isSigned(i8));
    try std.testing.expect(solution.isSigned(isize));
    try std.testing.expect(!solution.isSigned(u8));
    try std.testing.expect(!solution.isSigned(usize));
}

test "isSigned treats floats as signed and other types as unsigned" {
    try std.testing.expect(solution.isSigned(f32));
    try std.testing.expect(!solution.isSigned(bool));
    try std.testing.expect(!solution.isSigned(*i32));
}

test "arrayLen reads array lengths" {
    try std.testing.expectEqual(@as(usize, 5), solution.arrayLen([5]u8));
    try std.testing.expectEqual(@as(usize, 3), solution.arrayLen([3][4]u8));
    try std.testing.expectEqual(@as(usize, 0), solution.arrayLen([0]u32));
}

test "arrayLen excludes the sentinel and ignores non-arrays" {
    try std.testing.expectEqual(@as(usize, 2), solution.arrayLen([2:0]u8));
    try std.testing.expectEqual(@as(usize, 0), solution.arrayLen([]u8));
    try std.testing.expectEqual(@as(usize, 0), solution.arrayLen(u8));
}

test "childSize reads the child type size" {
    try std.testing.expectEqual(@as(usize, 4), solution.childSize(*u32));
    try std.testing.expectEqual(@as(usize, 8), solution.childSize([]const u64));
    try std.testing.expectEqual(@as(usize, 1), solution.childSize([*]u8));
    try std.testing.expectEqual(@as(usize, 2), solution.childSize([3]u16));
    try std.testing.expectEqual(@as(usize, 8), solution.childSize(?u64));
}

test "childSize returns 0 for types without a child" {
    try std.testing.expectEqual(@as(usize, 0), solution.childSize(u8));
    try std.testing.expectEqual(@as(usize, 0), solution.childSize(struct { a: u64 }));
}

test "isConstPointer reads the const attribute" {
    try std.testing.expect(solution.isConstPointer(*const u8));
    try std.testing.expect(solution.isConstPointer([]const u8));
    try std.testing.expect(solution.isConstPointer([*]const u8));
    try std.testing.expect(!solution.isConstPointer(*u8));
    try std.testing.expect(!solution.isConstPointer([]u8));
}

test "isConstPointer is false for non-pointers" {
    try std.testing.expect(!solution.isConstPointer(u8));
    try std.testing.expect(!solution.isConstPointer(?*const u8));
}

test "fieldCount counts struct fields" {
    try std.testing.expectEqual(@as(usize, 3), solution.fieldCount(struct { a: u8, b: bool, c: []const u8 }));
    try std.testing.expectEqual(@as(usize, 0), solution.fieldCount(struct {}));
    try std.testing.expectEqual(@as(usize, 0), solution.fieldCount(u8));
}
