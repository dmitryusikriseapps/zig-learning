const std = @import("std");
const c = @import("c");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;
const Store = solution.Store;

fn expectKeys(store: *const Store, expected: []const []const u8) !void {
    const keys = try store.keys(gpa);
    defer solution.freeKeys(gpa, keys);
    try std.testing.expectEqual(expected.len, keys.len);
    for (expected, keys) |want, got| try std.testing.expectEqualStrings(want, got);
}

test "open and close manage the C store" {
    const before = c.kv_live_objects();
    var store = try Store.open(4);
    try std.testing.expectEqual(before + 1, c.kv_live_objects());
    try std.testing.expectEqual(@as(usize, 0), store.count());
    store.close();
    try std.testing.expectEqual(before, c.kv_live_objects());
}

test "open rejects zero capacity and maps NULL" {
    const before = c.kv_live_objects();
    try std.testing.expectError(error.InvalidCapacity, Store.open(0));
    try std.testing.expectError(error.OutOfMemory, Store.open(std.math.maxInt(usize)));
    try std.testing.expectEqual(before, c.kv_live_objects());
}

test "put and get store borrowed values" {
    var store = try Store.open(4);
    defer store.close();
    try store.put(gpa, "name", "zig");
    try store.put(gpa, "version", "0.17.1");
    try std.testing.expectEqualStrings("zig", store.get("name").?);
    try std.testing.expectEqualStrings("0.17.1", store.get("version").?);
    try std.testing.expectEqual(@as(?[]const u8, null), store.get("missing"));
    try std.testing.expectEqual(@as(usize, 2), store.count());
}

test "put copies slices that are not zero-terminated" {
    var store = try Store.open(2);
    defer store.close();
    const text = "keyvalue";
    try store.put(gpa, text[0..3], text[3..]);
    try std.testing.expectEqualStrings("value", store.get("key").?);
    try store.put(gpa, "empty", "");
    try std.testing.expectEqualStrings("", store.get("empty").?);
}

test "put replaces a value in place" {
    var store = try Store.open(2);
    defer store.close();
    try store.put(gpa, "a", "1");
    try store.put(gpa, "b", "2");
    try store.put(gpa, "a", "10");
    try std.testing.expectEqualStrings("10", store.get("a").?);
    try std.testing.expectEqual(@as(usize, 2), store.count());
    try expectKeys(&store, &.{ "a", "b" });
}

test "put translates C status codes" {
    var store = try Store.open(1);
    defer store.close();
    try std.testing.expectError(error.InvalidKey, store.put(gpa, "", "x"));
    try std.testing.expectError(error.InvalidKey, store.put(gpa, "a=b", "x"));
    try store.put(gpa, "only", "1");
    try std.testing.expectError(error.Full, store.put(gpa, "other", "2"));
    try std.testing.expectEqual(@as(usize, 1), store.count());
}

test "put rejects embedded zero bytes" {
    var store = try Store.open(2);
    defer store.close();
    try std.testing.expectError(error.InvalidKey, store.put(gpa, "a\x00b", "x"));
    try std.testing.expectError(error.InvalidValue, store.put(gpa, "a", "x\x00y"));
    try std.testing.expectEqual(@as(usize, 0), store.count());
}

fn putOnce(allocator: std.mem.Allocator, store: *Store) !void {
    try store.put(allocator, "key", "value");
    _ = store.remove("key");
}

test "put leaks nothing when allocations fail" {
    var store = try Store.open(2);
    defer store.close();
    try std.testing.expectError(error.OutOfMemory, store.put(std.testing.failing_allocator, "key", "value"));
    try std.testing.expectEqual(@as(usize, 0), store.count());
    try std.testing.checkAllAllocationFailures(gpa, putOnce, .{&store});
    try std.testing.expectEqual(@as(usize, 0), store.count());
}

test "remove deletes entries" {
    var store = try Store.open(3);
    defer store.close();
    try store.put(gpa, "a", "1");
    try store.put(gpa, "b", "2");
    try store.put(gpa, "c", "3");
    try std.testing.expect(store.remove("b"));
    try std.testing.expect(!store.remove("b"));
    try std.testing.expectEqual(@as(?[]const u8, null), store.get("b"));
    try expectKeys(&store, &.{ "a", "c" });
    try store.put(gpa, "d", "4");
    try expectKeys(&store, &.{ "a", "c", "d" });
}

test "keys collects copies in insertion order" {
    var store = try Store.open(3);
    defer store.close();
    try expectKeys(&store, &.{});
    try store.put(gpa, "zeta", "1");
    try store.put(gpa, "alpha", "2");
    try store.put(gpa, "mid", "3");
    try expectKeys(&store, &.{ "zeta", "alpha", "mid" });
}

fn keysAndFree(allocator: std.mem.Allocator, store: *const Store) !void {
    const keys = try store.keys(allocator);
    solution.freeKeys(allocator, keys);
}

test "keys leaks nothing when allocations fail" {
    var store = try Store.open(4);
    defer store.close();
    try store.put(gpa, "one", "1");
    try store.put(gpa, "two", "2");
    try store.put(gpa, "three", "3");
    try std.testing.checkAllAllocationFailures(gpa, keysAndFree, .{@as(*const Store, &store)});
}

test "findKey stops at the first match" {
    var store = try Store.open(4);
    defer store.close();
    try store.put(gpa, "first", "same");
    try store.put(gpa, "second", "other");
    try store.put(gpa, "third", "same");
    try std.testing.expectEqualStrings("first", store.findKey("same").?);
    try std.testing.expectEqualStrings("second", store.findKey("other").?);
    try std.testing.expectEqual(@as(?[]const u8, null), store.findKey("none"));
    try std.testing.expectEqual(@as(?[]const u8, null), store.findKey("sam"));
}

test "serialize copies the C string and frees it" {
    const before = c.kv_live_objects();
    var store = try Store.open(3);
    defer store.close();
    try store.put(gpa, "host", "localhost");
    try store.put(gpa, "port", "8080");
    const text = try store.serialize(gpa);
    defer gpa.free(text);
    try std.testing.expectEqualStrings("host=localhost\nport=8080\n", text);
    try std.testing.expectEqual(before + 1, c.kv_live_objects());
}

test "serialize of an empty store" {
    var store = try Store.open(1);
    defer store.close();
    const text = try store.serialize(gpa);
    defer gpa.free(text);
    try std.testing.expectEqualStrings("", text);
}

test "serialize frees the C string when copying fails" {
    const before = c.kv_live_objects();
    var store = try Store.open(1);
    defer store.close();
    try store.put(gpa, "k", "v");
    try std.testing.expectError(error.OutOfMemory, store.serialize(std.testing.failing_allocator));
    try std.testing.expectEqual(before + 1, c.kv_live_objects());
}
