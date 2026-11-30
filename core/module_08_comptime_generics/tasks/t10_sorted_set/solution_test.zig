const std = @import("std");
const solution = @import("solution.zig");

fn ascending(a: i32, b: i32) bool {
    return a < b;
}

fn descending(a: u8, b: u8) bool {
    return a > b;
}

fn byLength(a: []const u8, b: []const u8) bool {
    return a.len < b.len;
}

fn alphabetical(a: []const u8, b: []const u8) bool {
    return std.mem.lessThan(u8, a, b);
}

test "new set is empty" {
    const set: solution.SortedSet(i32, 4, ascending) = .{};
    try std.testing.expectEqual(@as(usize, 0), set.items().len);
    try std.testing.expectEqual(@as(?i32, null), set.min());
    try std.testing.expectEqual(@as(?i32, null), set.max());
    try std.testing.expect(!set.contains(0));
}

test "insert keeps items sorted" {
    var set: solution.SortedSet(i32, 8, ascending) = .{};
    try std.testing.expect(try set.insert(5));
    try std.testing.expect(try set.insert(-1));
    try std.testing.expect(try set.insert(3));
    try std.testing.expect(try set.insert(10));
    try std.testing.expectEqualSlices(i32, &.{ -1, 3, 5, 10 }, set.items());
    try std.testing.expectEqual(@as(?i32, -1), set.min());
    try std.testing.expectEqual(@as(?i32, 10), set.max());
}

test "insert rejects duplicates" {
    var set: solution.SortedSet(i32, 4, ascending) = .{};
    try std.testing.expect(try set.insert(2));
    try std.testing.expect(!try set.insert(2));
    try std.testing.expectEqualSlices(i32, &.{2}, set.items());
}

test "insert into a full set returns SetFull" {
    var set: solution.SortedSet(i32, 2, ascending) = .{};
    _ = try set.insert(1);
    _ = try set.insert(2);
    try std.testing.expectError(error.SetFull, set.insert(3));
    try std.testing.expectEqualSlices(i32, &.{ 1, 2 }, set.items());
}

test "insert of a duplicate into a full set is not an error" {
    var set: solution.SortedSet(i32, 2, ascending) = .{};
    _ = try set.insert(1);
    _ = try set.insert(2);
    try std.testing.expect(!try set.insert(1));
}

test "custom ordering function controls the order" {
    var set: solution.SortedSet(u8, 5, descending) = .{};
    _ = try set.insertAll([_]u8{ 3, 9, 1 });
    try std.testing.expectEqualSlices(u8, &.{ 9, 3, 1 }, set.items());
    try std.testing.expectEqual(@as(?u8, 9), set.min());
    try std.testing.expectEqual(@as(?u8, 1), set.max());
}

test "ordering function defines equality" {
    var set: solution.SortedSet([]const u8, 4, byLength) = .{};
    try std.testing.expect(try set.insert("abc"));
    try std.testing.expect(!try set.insert("xyz"));
    try std.testing.expect(set.contains("123"));
    try std.testing.expectEqual(@as(usize, 1), set.items().len);
    try std.testing.expectEqualStrings("abc", set.items()[0]);
}

test "insertAll accepts tuples and arrays" {
    var set: solution.SortedSet(i32, 8, ascending) = .{};
    try std.testing.expectEqual(@as(usize, 3), try set.insertAll(.{ 4, -2, 7 }));
    try std.testing.expectEqual(@as(usize, 1), try set.insertAll([_]i32{ 4, 0, -2 }));
    try std.testing.expectEqualSlices(i32, &.{ -2, 0, 4, 7 }, set.items());
}

test "insertAll keeps earlier inserts on SetFull" {
    var set: solution.SortedSet(i32, 3, ascending) = .{};
    try std.testing.expectError(error.SetFull, set.insertAll(.{ 1, 2, 3, 4, 5 }));
    try std.testing.expectEqualSlices(i32, &.{ 1, 2, 3 }, set.items());
}

test "contains finds present values only" {
    var set: solution.SortedSet(i32, 16, ascending) = .{};
    _ = try set.insertAll(.{ 1, 3, 5, 7, 9, 11, 13 });
    try std.testing.expect(set.contains(1));
    try std.testing.expect(set.contains(7));
    try std.testing.expect(set.contains(13));
    try std.testing.expect(!set.contains(0));
    try std.testing.expect(!set.contains(8));
    try std.testing.expect(!set.contains(14));
}

test "remove deletes values and keeps order" {
    var set: solution.SortedSet([]const u8, 4, alphabetical) = .{};
    _ = try set.insertAll(.{ "pear", "apple", "fig" });
    try std.testing.expect(set.remove("fig"));
    try std.testing.expect(!set.remove("fig"));
    try std.testing.expectEqual(@as(usize, 2), set.items().len);
    try std.testing.expectEqualStrings("apple", set.items()[0]);
    try std.testing.expectEqualStrings("pear", set.items()[1]);
}

test "remove frees capacity" {
    var set: solution.SortedSet(i32, 1, ascending) = .{};
    _ = try set.insert(1);
    try std.testing.expect(set.remove(1));
    try std.testing.expect(!set.remove(1));
    try std.testing.expect(try set.insert(2));
    try std.testing.expectEqual(@as(?i32, 2), set.max());
}
