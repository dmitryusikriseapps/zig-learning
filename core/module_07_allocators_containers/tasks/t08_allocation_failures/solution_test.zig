const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

fn expectNames(expected: []const []const u8, registry: *const solution.Registry) !void {
    try std.testing.expectEqual(expected.len, registry.count());
    for (expected, registry.names.items) |want, got| try std.testing.expectEqualStrings(want, got);
}

test "add stores copies in order" {
    var registry: solution.Registry = .{};
    defer registry.deinit(gpa);
    var name = [_]u8{ 'a', 'd', 'a' };
    try registry.add(gpa, &name);
    try registry.add(gpa, "bob");
    name[0] = 'x';
    try expectNames(&.{ "ada", "bob" }, &registry);
}

test "addAll appends every name" {
    var registry: solution.Registry = .{};
    defer registry.deinit(gpa);
    try registry.add(gpa, "first");
    try registry.addAll(gpa, &.{ "second", "third" });
    try registry.addAll(gpa, &.{});
    try expectNames(&.{ "first", "second", "third" }, &registry);
}

test "contains finds registered names" {
    var registry: solution.Registry = .{};
    defer registry.deinit(gpa);
    try registry.addAll(gpa, &.{ "x", "y" });
    try std.testing.expect(registry.contains("y"));
    try std.testing.expect(!registry.contains("z"));
}

test "remove frees the first match and keeps order" {
    var registry: solution.Registry = .{};
    defer registry.deinit(gpa);
    try registry.addAll(gpa, &.{ "a", "b", "a", "c" });
    try std.testing.expect(registry.remove(gpa, "a"));
    try expectNames(&.{ "b", "a", "c" }, &registry);
    try std.testing.expect(!registry.remove(gpa, "missing"));
    try expectNames(&.{ "b", "a", "c" }, &registry);
}

test "count of an empty registry is zero" {
    var registry: solution.Registry = .{};
    defer registry.deinit(gpa);
    try std.testing.expectEqual(@as(usize, 0), registry.count());
}

fn addScenario(allocator: std.mem.Allocator) !void {
    var registry: solution.Registry = .{};
    defer registry.deinit(allocator);
    try registry.add(allocator, "alpha");
    registry.add(allocator, "beta") catch |err| {
        try expectNames(&.{"alpha"}, &registry);
        return err;
    };
    try expectNames(&.{ "alpha", "beta" }, &registry);
}

test "add leaves the registry unchanged under every allocation failure" {
    try std.testing.checkAllAllocationFailures(gpa, addScenario, .{});
}

fn addAllScenario(allocator: std.mem.Allocator, names: []const []const u8) !void {
    var registry: solution.Registry = .{};
    defer registry.deinit(allocator);
    try registry.add(allocator, "seed");
    registry.addAll(allocator, names) catch |err| {
        try expectNames(&.{"seed"}, &registry);
        return err;
    };
    try std.testing.expectEqual(names.len + 1, registry.count());
}

test "addAll adds all or nothing under every allocation failure" {
    const names: []const []const u8 = &.{ "one", "two", "three", "four", "five", "six", "seven", "eight", "nine" };
    try std.testing.checkAllAllocationFailures(gpa, addAllScenario, .{names});
}

test "leakCount reports no leaks when everything is freed" {
    try std.testing.expectEqual(@as(usize, 0), try solution.leakCount(gpa, 10, 10));
}

test "leakCount reports unfreed allocations" {
    try std.testing.expectEqual(@as(usize, 3), try solution.leakCount(gpa, 10, 7));
    try std.testing.expectEqual(@as(usize, 1), try solution.leakCount(gpa, 1, 0));
}

test "leakCount with no allocations reports no leaks" {
    try std.testing.expectEqual(@as(usize, 0), try solution.leakCount(gpa, 0, 0));
}

test "leakCount reports allocation failure" {
    try std.testing.expectError(error.OutOfMemory, solution.leakCount(std.testing.failing_allocator, 1, 1));
}
