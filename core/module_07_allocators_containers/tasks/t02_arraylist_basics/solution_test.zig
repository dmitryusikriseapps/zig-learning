const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

test "evens keeps even numbers in order" {
    const result = try solution.evens(gpa, &.{ 1, 2, 3, 4, -6, 7, 0 });
    defer gpa.free(result);
    try std.testing.expectEqualSlices(i32, &.{ 2, 4, -6, 0 }, result);
}

test "evens of input without even numbers is empty" {
    const result = try solution.evens(gpa, &.{ 1, 3, -5 });
    defer gpa.free(result);
    try std.testing.expectEqual(@as(usize, 0), result.len);
}

test "evens of empty input is empty" {
    const result = try solution.evens(gpa, &.{});
    defer gpa.free(result);
    try std.testing.expectEqual(@as(usize, 0), result.len);
}

test "evens reports allocation failure" {
    try std.testing.expectError(error.OutOfMemory, solution.evens(std.testing.failing_allocator, &.{ 2, 4 }));
}

test "appendDigits appends decimal digits" {
    var list: std.ArrayList(u8) = .empty;
    defer list.deinit(gpa);
    try list.appendSlice(gpa, "n=");
    try solution.appendDigits(gpa, &list, 1205);
    try std.testing.expectEqualStrings("n=1205", list.items);
}

test "appendDigits appends zero" {
    var list: std.ArrayList(u8) = .empty;
    defer list.deinit(gpa);
    try solution.appendDigits(gpa, &list, 0);
    try std.testing.expectEqualStrings("0", list.items);
}

test "appendDigits appends the largest u32" {
    var list: std.ArrayList(u8) = .empty;
    defer list.deinit(gpa);
    try solution.appendDigits(gpa, &list, 4_294_967_295);
    try solution.appendDigits(gpa, &list, 7);
    try std.testing.expectEqualStrings("42949672957", list.items);
}

test "appendDigits leaves the list unchanged on failure" {
    var list: std.ArrayList(u8) = .empty;
    try std.testing.expectError(error.OutOfMemory, solution.appendDigits(std.testing.failing_allocator, &list, 123));
    try std.testing.expectEqual(@as(usize, 0), list.items.len);
}

test "removeAll removes every match and keeps order" {
    var list: std.ArrayList(i32) = .empty;
    defer list.deinit(gpa);
    try list.appendSlice(gpa, &.{ 3, 1, 3, 2, 3, 3, 4 });
    try std.testing.expectEqual(@as(usize, 4), solution.removeAll(&list, 3));
    try std.testing.expectEqualSlices(i32, &.{ 1, 2, 4 }, list.items);
}

test "removeAll without matches changes nothing" {
    var list: std.ArrayList(i32) = .empty;
    defer list.deinit(gpa);
    try list.appendSlice(gpa, &.{ 1, 2 });
    try std.testing.expectEqual(@as(usize, 0), solution.removeAll(&list, 9));
    try std.testing.expectEqualSlices(i32, &.{ 1, 2 }, list.items);
}

test "removeAll can empty the list" {
    var list: std.ArrayList(i32) = .empty;
    defer list.deinit(gpa);
    try list.appendSlice(gpa, &.{ 5, 5, 5 });
    try std.testing.expectEqual(@as(usize, 3), solution.removeAll(&list, 5));
    try std.testing.expectEqual(@as(usize, 0), list.items.len);
}

test "popSum sums items from the end" {
    var list: std.ArrayList(i32) = .empty;
    defer list.deinit(gpa);
    try list.appendSlice(gpa, &.{ 1, 2, 3, 4 });
    try std.testing.expectEqual(@as(i64, 7), solution.popSum(&list, 2));
    try std.testing.expectEqualSlices(i32, &.{ 1, 2 }, list.items);
}

test "popSum stops when the list is empty" {
    var list: std.ArrayList(i32) = .empty;
    defer list.deinit(gpa);
    try list.appendSlice(gpa, &.{ 10, -3 });
    try std.testing.expectEqual(@as(i64, 7), solution.popSum(&list, 5));
    try std.testing.expectEqual(@as(usize, 0), list.items.len);
    try std.testing.expectEqual(@as(i64, 0), solution.popSum(&list, 1));
}

test "popSum does not overflow i32" {
    var list: std.ArrayList(i32) = .empty;
    defer list.deinit(gpa);
    try list.appendSlice(gpa, &.{ 2_147_483_647, 2_147_483_647 });
    try std.testing.expectEqual(@as(i64, 4_294_967_294), solution.popSum(&list, 2));
}
