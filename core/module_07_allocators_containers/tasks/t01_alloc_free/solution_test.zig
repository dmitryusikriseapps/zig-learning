const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

test "duplicate copies the text" {
    const source = "hello";
    const copy = try solution.duplicate(gpa, source);
    defer gpa.free(copy);
    try std.testing.expectEqualStrings("hello", copy);
    try std.testing.expect(copy.ptr != source.ptr);
}

test "duplicate copy is independent of the source" {
    var source = [_]u8{ 'a', 'b', 'c' };
    const copy = try solution.duplicate(gpa, &source);
    defer gpa.free(copy);
    source[0] = 'z';
    try std.testing.expectEqualStrings("abc", copy);
}

test "duplicate handles empty text" {
    const copy = try solution.duplicate(gpa, "");
    defer gpa.free(copy);
    try std.testing.expectEqual(@as(usize, 0), copy.len);
}

test "duplicate reports allocation failure" {
    try std.testing.expectError(error.OutOfMemory, solution.duplicate(std.testing.failing_allocator, "x"));
}

test "repeatByte fills every byte" {
    const bytes = try solution.repeatByte(gpa, '*', 4);
    defer gpa.free(bytes);
    try std.testing.expectEqualStrings("****", bytes);
}

test "repeatByte with zero count returns an empty slice" {
    const bytes = try solution.repeatByte(gpa, '*', 0);
    defer gpa.free(bytes);
    try std.testing.expectEqual(@as(usize, 0), bytes.len);
}

test "repeatByte reports allocation failure" {
    try std.testing.expectError(error.OutOfMemory, solution.repeatByte(std.testing.failing_allocator, 'a', 3));
}

test "sequence counts up from start" {
    const values = try solution.sequence(gpa, -2, 5);
    defer gpa.free(values);
    try std.testing.expectEqualSlices(i64, &.{ -2, -1, 0, 1, 2 }, values);
}

test "sequence with zero length returns an empty slice" {
    const values = try solution.sequence(gpa, 10, 0);
    defer gpa.free(values);
    try std.testing.expectEqual(@as(usize, 0), values.len);
}

test "sequence reports allocation failure" {
    try std.testing.expectError(error.OutOfMemory, solution.sequence(std.testing.failing_allocator, 0, 2));
}

test "createCounter stores the initial value" {
    const counter = try solution.createCounter(gpa, 41);
    defer solution.destroyCounter(gpa, counter);
    try std.testing.expectEqual(@as(u32, 41), counter.*);
    counter.* += 1;
    try std.testing.expectEqual(@as(u32, 42), counter.*);
}

test "createCounter returns distinct counters" {
    const a = try solution.createCounter(gpa, 1);
    defer solution.destroyCounter(gpa, a);
    const b = try solution.createCounter(gpa, 2);
    defer solution.destroyCounter(gpa, b);
    try std.testing.expect(a != b);
    try std.testing.expectEqual(@as(u32, 1), a.*);
    try std.testing.expectEqual(@as(u32, 2), b.*);
}

test "createCounter reports allocation failure" {
    try std.testing.expectError(error.OutOfMemory, solution.createCounter(std.testing.failing_allocator, 0));
}

test "grow extends and fills" {
    const old = try gpa.dupe(u8, "ab");
    const grown = try solution.grow(gpa, old, 5, '.');
    defer gpa.free(grown);
    try std.testing.expectEqualStrings("ab...", grown);
}

test "grow shrinks" {
    const old = try gpa.dupe(u8, "abcdef");
    const shrunk = try solution.grow(gpa, old, 3, '.');
    defer gpa.free(shrunk);
    try std.testing.expectEqualStrings("abc", shrunk);
}

test "grow from an empty slice" {
    const grown = try solution.grow(gpa, &.{}, 2, 'x');
    defer gpa.free(grown);
    try std.testing.expectEqualStrings("xx", grown);
}

test "grow keeps old owned by the caller on failure" {
    var failing = std.testing.FailingAllocator.init(gpa, .{ .fail_index = 1, .resize_fail_index = 0 });
    const allocator = failing.allocator();
    const old = try allocator.dupe(u8, "abc");
    defer allocator.free(old);
    try std.testing.expectError(error.OutOfMemory, solution.grow(allocator, old, 4096, 0));
    try std.testing.expectEqualStrings("abc", old);
}
