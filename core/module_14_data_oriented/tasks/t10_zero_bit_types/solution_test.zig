const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

test "firstRepeat finds the first item seen before" {
    try std.testing.expectEqual(@as(?u32, 3), try solution.firstRepeat(gpa, &.{ 5, 3, 7, 3, 5 }));
    try std.testing.expectEqual(@as(?u32, 5), try solution.firstRepeat(gpa, &.{ 5, 3, 7, 5, 3 }));
    try std.testing.expectEqual(@as(?u32, 0), try solution.firstRepeat(gpa, &.{ 0, 0 }));
    try std.testing.expectEqual(@as(?u32, 9), try solution.firstRepeat(gpa, &.{ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 9 }));
}

test "firstRepeat returns null when all items are distinct" {
    try std.testing.expectEqual(@as(?u32, null), try solution.firstRepeat(gpa, &.{}));
    try std.testing.expectEqual(@as(?u32, null), try solution.firstRepeat(gpa, &.{42}));
    try std.testing.expectEqual(@as(?u32, null), try solution.firstRepeat(gpa, &.{ 1, 2, 3, std.math.maxInt(u32) }));
}

test "firstRepeat reports allocation failure" {
    var failing = std.testing.FailingAllocator.init(gpa, .{ .fail_index = 0 });
    try std.testing.expectError(error.OutOfMemory, solution.firstRepeat(failing.allocator(), &.{ 1, 2, 1 }));
}

test "dedupe keeps the first occurrence of each item in order" {
    const unique = try solution.dedupe(gpa, &.{ 4, 1, 4, 4, 2, 1, 9, 2 });
    defer gpa.free(unique);
    try std.testing.expectEqualSlices(u32, &.{ 4, 1, 2, 9 }, unique);
}

test "dedupe handles empty and long inputs" {
    const empty = try solution.dedupe(gpa, &.{});
    defer gpa.free(empty);
    try std.testing.expectEqual(@as(usize, 0), empty.len);

    var items: [200]u32 = undefined;
    for (&items, 0..) |*item, i| item.* = @intCast((i * 7) % 50);
    const unique = try solution.dedupe(gpa, &items);
    defer gpa.free(unique);
    try std.testing.expectEqual(@as(usize, 50), unique.len);
    try std.testing.expectEqualSlices(u32, &.{ 0, 7, 14, 21, 28, 35, 42, 49, 6, 13 }, unique[0..10]);
}

fn dedupeAll(allocator: std.mem.Allocator) !void {
    const unique = try solution.dedupe(allocator, &.{ 3, 1, 3, 2, 1, 5, 8, 13, 21, 34, 55, 89, 144, 233 });
    allocator.free(unique);
}

test "dedupe frees everything when an allocation fails" {
    try std.testing.checkAllAllocationFailures(gpa, dedupeAll, .{});
}

test "soaBytes counts only fields with a size" {
    const Point = struct { x: f32, y: f32 };
    try std.testing.expectEqual(@as(usize, 0), solution.soaBytes(Point, 0));
    try std.testing.expectEqual(@as(usize, 80), solution.soaBytes(Point, 10));
    const Tagged = struct {
        x: f32,
        selected: void,
        layer: u0,
        none: [0]u64,
        markers: [4]void,
        empty: struct {},
        nested: struct { a: void, b: u0 },
        id: u16,
    };
    try std.testing.expectEqual(@as(usize, 60), solution.soaBytes(Tagged, 10));
}

test "soaBytes has no padding between columns" {
    const Mixed = struct { a: u64, b: u8, c: bool };
    try std.testing.expectEqual(@as(usize, 10), solution.soaBytes(Mixed, 1));
    try std.testing.expectEqual(@as(usize, 1000), solution.soaBytes(Mixed, 100));
    const OnlyMarkers = struct { a: void, b: u0 };
    try std.testing.expectEqual(@as(usize, 0), solution.soaBytes(OnlyMarkers, 1_000_000));
}

test "soaBytes shows that void values cost nothing in an array hash map" {
    const SetData = std.array_hash_map.Auto(u32, void).Data;
    const FlagData = std.array_hash_map.Auto(u32, bool).Data;
    try std.testing.expectEqual(@as(usize, 400), solution.soaBytes(SetData, 100));
    try std.testing.expectEqual(@as(usize, 500), solution.soaBytes(FlagData, 100));
}

test "Groups collects values per key in order" {
    var groups: solution.Groups(u8, u32) = .{};
    defer groups.deinit(gpa);
    try std.testing.expectEqual(@as(usize, 0), groups.keys().len);
    try std.testing.expectEqual(@as(usize, 0), groups.values('a').len);
    try std.testing.expectEqual(@as(usize, 0), groups.total());

    try groups.add(gpa, 'b', 10);
    try groups.add(gpa, 'a', 20);
    try groups.add(gpa, 'b', 30);
    try groups.add(gpa, 'c', 40);
    try groups.add(gpa, 'b', 50);
    try std.testing.expectEqualSlices(u8, "bac", groups.keys());
    try std.testing.expectEqualSlices(u32, &.{ 10, 30, 50 }, groups.values('b'));
    try std.testing.expectEqualSlices(u32, &.{20}, groups.values('a'));
    try std.testing.expectEqual(@as(usize, 3), groups.count('b'));
    try std.testing.expectEqual(@as(usize, 0), groups.count('z'));
    try std.testing.expectEqual(@as(usize, 5), groups.total());
}

test "Groups.remove drops a group and keeps the order of the others" {
    var groups: solution.Groups(u8, u32) = .{};
    defer groups.deinit(gpa);
    for ("abcab", 0..) |key, i| try groups.add(gpa, key, @intCast(i));
    try std.testing.expect(groups.remove(gpa, 'a'));
    try std.testing.expect(!groups.remove(gpa, 'a'));
    try std.testing.expect(!groups.remove(gpa, 'z'));
    try std.testing.expectEqualSlices(u8, "bc", groups.keys());
    try std.testing.expectEqual(@as(usize, 0), groups.count('a'));
    try std.testing.expectEqual(@as(usize, 3), groups.total());
    try groups.add(gpa, 'a', 7);
    try std.testing.expectEqualSlices(u8, "bca", groups.keys());
    try std.testing.expectEqualSlices(u32, &.{7}, groups.values('a'));
}

test "Groups with void values is an ordered set with counters" {
    var groups: solution.Groups(u8, void) = .{};
    defer groups.deinit(gpa);
    for ("mississippi") |letter| try groups.add(gpa, letter, {});
    try std.testing.expectEqualSlices(u8, "misp", groups.keys());
    try std.testing.expectEqual(@as(usize, 1), groups.count('m'));
    try std.testing.expectEqual(@as(usize, 4), groups.count('i'));
    try std.testing.expectEqual(@as(usize, 4), groups.count('s'));
    try std.testing.expectEqual(@as(usize, 2), groups.count('p'));
    try std.testing.expectEqual(@as(usize, 0), groups.count('x'));
    try std.testing.expectEqual(@as(usize, 2), groups.values('p').len);
    try std.testing.expectEqual(@as(usize, 11), groups.total());
}

fn expectCountingIsFree(comptime V: type, value: V) !void {
    var failing = std.testing.FailingAllocator.init(gpa, .{});
    const allocator = failing.allocator();
    var groups: solution.Groups(u32, V) = .{};
    defer groups.deinit(allocator);
    try groups.add(allocator, 1, value);
    try groups.add(allocator, 2, value);
    // From now on every allocation fails.
    failing.fail_index = failing.alloc_index;
    for (0..1000) |_| {
        try groups.add(allocator, 1, value);
        try groups.add(allocator, 2, value);
    }
    try std.testing.expectEqual(@as(usize, 1001), groups.count(1));
    try std.testing.expectEqual(@as(usize, 1001), groups.count(2));
    try std.testing.expectEqual(@as(usize, 2002), groups.total());
    try std.testing.expectEqualSlices(u32, &.{ 1, 2 }, groups.keys());
}

test "Groups never allocates to count zero-bit values" {
    try expectCountingIsFree(void, {});
    try expectCountingIsFree(u0, 0);
    try expectCountingIsFree([0]u64, .{});
    try expectCountingIsFree(struct {}, .{});
    try expectCountingIsFree(struct { a: void, b: [3]u0 }, .{ .a = {}, .b = .{ 0, 0, 0 } });
}

test "Groups with a void key has a single group" {
    var groups: solution.Groups(void, u16) = .{};
    defer groups.deinit(gpa);
    try groups.add(gpa, {}, 3);
    try groups.add(gpa, {}, 1);
    try groups.add(gpa, {}, 2);
    try std.testing.expectEqual(@as(usize, 1), groups.keys().len);
    try std.testing.expectEqualSlices(u16, &.{ 3, 1, 2 }, groups.values({}));
    try std.testing.expect(groups.remove(gpa, {}));
    try std.testing.expectEqual(@as(usize, 0), groups.total());
}

test "Groups.add leaves the groups unchanged when an allocation fails" {
    var failing = std.testing.FailingAllocator.init(gpa, .{ .fail_index = 0 });
    const allocator = failing.allocator();
    var groups: solution.Groups(u8, u32) = .{};
    defer groups.deinit(allocator);
    try std.testing.expectError(error.OutOfMemory, groups.add(allocator, 'a', 1));
    try std.testing.expectEqual(@as(usize, 0), groups.keys().len);

    // The map entry can be allocated, the new value list cannot.
    failing.fail_index = failing.alloc_index + 1;
    try std.testing.expectError(error.OutOfMemory, groups.add(allocator, 'a', 1));
    try std.testing.expectEqual(@as(usize, 0), groups.keys().len);
    try std.testing.expectEqual(@as(usize, 0), groups.total());

    failing.fail_index = std.math.maxInt(usize);
    try groups.add(allocator, 'a', 1);
    failing.fail_index = failing.alloc_index;
    try std.testing.expectError(error.OutOfMemory, groups.add(allocator, 'b', 2));
    try std.testing.expectEqualSlices(u8, "a", groups.keys());
    try std.testing.expectEqualSlices(u32, &.{1}, groups.values('a'));
}

fn groupAll(allocator: std.mem.Allocator) !void {
    var groups: solution.Groups(u16, u64) = .{};
    defer groups.deinit(allocator);
    for (0..40) |i| try groups.add(allocator, @intCast(i % 12), i);
    _ = groups.remove(allocator, 3);
    try std.testing.expectEqual(@as(usize, 36), groups.total());
}

test "Groups frees everything when an allocation fails" {
    try std.testing.checkAllAllocationFailures(gpa, groupAll, .{});
}
