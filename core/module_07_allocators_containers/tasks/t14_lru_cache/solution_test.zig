const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

fn expectOrder(allocator: std.mem.Allocator, expected: []const []const u8, cache: *const solution.LruCache) !void {
    const keys = try cache.keysByRecency(allocator);
    defer allocator.free(keys);
    try std.testing.expectEqual(expected.len, keys.len);
    for (expected, keys) |want, got| try std.testing.expectEqualStrings(want, got);
}

test "put and get store values" {
    var cache = solution.LruCache.init(3);
    defer cache.deinit(gpa);
    try cache.put(gpa, "a", 1);
    try cache.put(gpa, "b", 2);
    try std.testing.expectEqual(@as(?u32, 1), cache.get("a"));
    try std.testing.expectEqual(@as(?u32, 2), cache.get("b"));
    try std.testing.expectEqual(@as(?u32, null), cache.get("c"));
    try std.testing.expectEqual(@as(usize, 2), cache.count());
}

test "put copies the key" {
    var cache = solution.LruCache.init(2);
    defer cache.deinit(gpa);
    var key = [_]u8{ 'k', 'e', 'y' };
    try cache.put(gpa, &key, 7);
    key[0] = 'x';
    try std.testing.expectEqual(@as(?u32, 7), cache.get("key"));
    try std.testing.expectEqual(@as(?u32, null), cache.get("xey"));
}

test "put updates an existing key without growing" {
    var cache = solution.LruCache.init(2);
    defer cache.deinit(gpa);
    try cache.put(gpa, "a", 1);
    try cache.put(gpa, "b", 2);
    try cache.put(gpa, "a", 10);
    try std.testing.expectEqual(@as(usize, 2), cache.count());
    try std.testing.expectEqual(@as(?u32, 10), cache.peek("a"));
    try expectOrder(gpa, &.{ "a", "b" }, &cache);
}

test "put evicts the least recently used entry" {
    var cache = solution.LruCache.init(2);
    defer cache.deinit(gpa);
    try cache.put(gpa, "a", 1);
    try cache.put(gpa, "b", 2);
    _ = cache.get("a");
    try cache.put(gpa, "c", 3);
    try std.testing.expectEqual(@as(?u32, null), cache.peek("b"));
    try std.testing.expectEqual(@as(?u32, 1), cache.peek("a"));
    try std.testing.expectEqual(@as(?u32, 3), cache.peek("c"));
    try expectOrder(gpa, &.{ "c", "a" }, &cache);
}

test "capacity of one keeps only the newest entry" {
    var cache = solution.LruCache.init(1);
    defer cache.deinit(gpa);
    try cache.put(gpa, "a", 1);
    try cache.put(gpa, "b", 2);
    try std.testing.expectEqual(@as(usize, 1), cache.count());
    try expectOrder(gpa, &.{"b"}, &cache);
}

test "get changes the recency order and peek does not" {
    var cache = solution.LruCache.init(3);
    defer cache.deinit(gpa);
    try cache.put(gpa, "a", 1);
    try cache.put(gpa, "b", 2);
    try cache.put(gpa, "c", 3);
    try std.testing.expectEqual(@as(?u32, 1), cache.peek("a"));
    try expectOrder(gpa, &.{ "c", "b", "a" }, &cache);
    try std.testing.expectEqual(@as(?u32, 1), cache.get("a"));
    try expectOrder(gpa, &.{ "a", "c", "b" }, &cache);
    try std.testing.expectEqual(@as(?u32, null), cache.peek("z"));
}

test "remove frees the entry" {
    var cache = solution.LruCache.init(3);
    defer cache.deinit(gpa);
    try cache.put(gpa, "a", 1);
    try cache.put(gpa, "b", 2);
    try cache.put(gpa, "c", 3);
    try std.testing.expect(cache.remove(gpa, "b"));
    try std.testing.expect(!cache.remove(gpa, "b"));
    try expectOrder(gpa, &.{ "c", "a" }, &cache);
    try std.testing.expect(cache.remove(gpa, "c"));
    try std.testing.expect(cache.remove(gpa, "a"));
    try std.testing.expectEqual(@as(usize, 0), cache.count());
    try cache.put(gpa, "d", 4);
    try expectOrder(gpa, &.{"d"}, &cache);
}

test "keysByRecency of an empty cache is empty" {
    var cache = solution.LruCache.init(2);
    defer cache.deinit(gpa);
    try expectOrder(gpa, &.{}, &cache);
}

test "keysByRecency reports allocation failure" {
    var cache = solution.LruCache.init(2);
    defer cache.deinit(gpa);
    try cache.put(gpa, "a", 1);
    try std.testing.expectError(error.OutOfMemory, cache.keysByRecency(std.testing.failing_allocator));
}

fn putScenario(allocator: std.mem.Allocator) !void {
    var cache = solution.LruCache.init(2);
    defer cache.deinit(allocator);
    try cache.put(allocator, "a", 1);
    try cache.put(allocator, "b", 2);
    cache.put(allocator, "c", 3) catch |err| {
        try std.testing.expectEqual(@as(usize, 2), cache.count());
        try std.testing.expectEqual(@as(?u32, 1), cache.peek("a"));
        try std.testing.expectEqual(@as(?u32, 2), cache.peek("b"));
        try expectOrder(gpa, &.{ "b", "a" }, &cache);
        return err;
    };
    try expectOrder(gpa, &.{ "c", "b" }, &cache);
}

test "put leaves the cache unchanged under every allocation failure" {
    try std.testing.checkAllAllocationFailures(gpa, putScenario, .{});
}
