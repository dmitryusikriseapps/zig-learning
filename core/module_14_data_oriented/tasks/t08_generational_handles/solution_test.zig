const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;
const Handle = solution.Handle;

test "insert and get return stored values" {
    try std.testing.expectEqual(16, @bitSizeOf(Handle));
    try std.testing.expectEqual(1024, solution.max_slots);
    const handle: Handle = .{ .index = 5, .generation = 3 };
    try std.testing.expectEqual(@as(u16, 5 | (3 << 10)), @as(u16, @bitCast(handle)));
    var pool: solution.Pool([]const u8) = .{};
    defer pool.deinit(gpa);
    const a = try pool.insert(gpa, "alpha");
    const b = try pool.insert(gpa, "beta");
    try std.testing.expectEqual(Handle{ .index = 0, .generation = 0 }, a);
    try std.testing.expectEqual(Handle{ .index = 1, .generation = 0 }, b);
    try std.testing.expectEqualStrings("alpha", pool.get(a).?.*);
    try std.testing.expectEqualStrings("beta", pool.get(b).?.*);
    try std.testing.expectEqual(@as(usize, 2), pool.count());
}

test "get returns a pointer that modifies the stored value" {
    var pool: solution.Pool(u32) = .{};
    defer pool.deinit(gpa);
    const handle = try pool.insert(gpa, 1);
    pool.get(handle).?.* += 41;
    try std.testing.expectEqual(@as(u32, 42), pool.get(handle).?.*);
}

test "handles stay valid while the storage grows" {
    var pool: solution.Pool(u64) = .{};
    defer pool.deinit(gpa);
    const first = try pool.insert(gpa, 7);
    for (0..500) |i| _ = try pool.insert(gpa, i);
    try std.testing.expectEqual(@as(u64, 7), pool.get(first).?.*);
    try std.testing.expectEqual(@as(usize, 501), pool.count());
}

test "remove returns the value and makes the handle stale" {
    var pool: solution.Pool(u32) = .{};
    defer pool.deinit(gpa);
    const a = try pool.insert(gpa, 10);
    const b = try pool.insert(gpa, 20);
    try std.testing.expectEqual(@as(?u32, 10), pool.remove(a));
    try std.testing.expect(!pool.contains(a));
    try std.testing.expectEqual(@as(?*u32, null), pool.get(a));
    try std.testing.expectEqual(@as(?u32, null), pool.remove(a));
    try std.testing.expect(pool.contains(b));
    try std.testing.expectEqual(@as(usize, 1), pool.count());
}

test "unknown handles are stale" {
    var pool: solution.Pool(u32) = .{};
    defer pool.deinit(gpa);
    try std.testing.expect(!pool.contains(.{ .index = 0, .generation = 0 }));
    const a = try pool.insert(gpa, 1);
    try std.testing.expect(!pool.contains(.{ .index = 1, .generation = 0 }));
    try std.testing.expect(!pool.contains(.{ .index = a.index, .generation = 1 }));
    try std.testing.expectEqual(@as(?*u32, null), pool.get(.{ .index = 1023, .generation = 63 }));
}

test "insert reuses the most recently freed slot with a new generation" {
    var pool: solution.Pool(u8) = .{};
    defer pool.deinit(gpa);
    const a = try pool.insert(gpa, 1);
    const b = try pool.insert(gpa, 2);
    _ = try pool.insert(gpa, 3);
    _ = pool.remove(a);
    _ = pool.remove(b);
    const reused_b = try pool.insert(gpa, 4);
    try std.testing.expectEqual(Handle{ .index = 1, .generation = 1 }, reused_b);
    const reused_a = try pool.insert(gpa, 5);
    try std.testing.expectEqual(Handle{ .index = 0, .generation = 1 }, reused_a);
    const fresh = try pool.insert(gpa, 6);
    try std.testing.expectEqual(Handle{ .index = 3, .generation = 0 }, fresh);
    try std.testing.expectEqual(@as(?*u8, null), pool.get(a));
    try std.testing.expectEqual(@as(u8, 5), pool.get(reused_a).?.*);
}

test "generations wrap around after 64 reuses" {
    var pool: solution.Pool(u8) = .{};
    defer pool.deinit(gpa);
    const original = try pool.insert(gpa, 0);
    var handle = original;
    for (1..64) |i| {
        _ = pool.remove(handle);
        handle = try pool.insert(gpa, @intCast(i));
        try std.testing.expect(!pool.contains(original));
    }
    try std.testing.expectEqual(@as(u6, 63), handle.generation);
    _ = pool.remove(handle);
    handle = try pool.insert(gpa, 99);
    try std.testing.expectEqual(original, handle);
    try std.testing.expectEqual(@as(u8, 99), pool.get(original).?.*);
}

test "insert fails when every slot is in use" {
    var pool: solution.Pool(u8) = .{};
    defer pool.deinit(gpa);
    for (0..solution.max_slots) |_| _ = try pool.insert(gpa, 0);
    try std.testing.expectError(error.PoolFull, pool.insert(gpa, 1));
    _ = pool.remove(.{ .index = 512, .generation = 0 });
    try std.testing.expectEqual(Handle{ .index = 512, .generation = 1 }, try pool.insert(gpa, 1));
    try std.testing.expectError(error.PoolFull, pool.insert(gpa, 1));
}

test "remove never fails after any number of inserts" {
    var pool: solution.Pool(u16) = .{};
    defer pool.deinit(gpa);
    var buffer: [100]Handle = undefined;
    for (&buffer, 0..) |*handle, i| handle.* = try pool.insert(gpa, @intCast(i));
    for (buffer) |handle| try std.testing.expect(pool.remove(handle) != null);
    try std.testing.expectEqual(@as(usize, 0), pool.count());
}

test "handles lists live values in slot order" {
    var pool: solution.Pool(u8) = .{};
    defer pool.deinit(gpa);
    var buffer: [8]Handle = undefined;
    try std.testing.expectEqual(@as(usize, 0), pool.handles(&buffer).len);
    const a = try pool.insert(gpa, 1);
    const b = try pool.insert(gpa, 2);
    const c = try pool.insert(gpa, 3);
    _ = pool.remove(b);
    try std.testing.expectEqualSlices(Handle, &.{ a, c }, pool.handles(&buffer));
    const d = try pool.insert(gpa, 4);
    try std.testing.expectEqualSlices(Handle, &.{ a, d, c }, pool.handles(&buffer));
}

test "a failed insert leaves the pool unchanged" {
    var failing = std.testing.FailingAllocator.init(gpa, .{ .fail_index = 0 });
    var pool: solution.Pool(u8) = .{};
    defer pool.deinit(failing.allocator());
    try std.testing.expectError(error.OutOfMemory, pool.insert(failing.allocator(), 1));
    try std.testing.expectEqual(@as(usize, 0), pool.count());
    try std.testing.expect(!pool.contains(.{ .index = 0, .generation = 0 }));
}

fn insertRemoveInsert(allocator: std.mem.Allocator) !void {
    var pool: solution.Pool(u32) = .{};
    defer pool.deinit(allocator);
    var handles: [20]Handle = undefined;
    for (&handles, 0..) |*handle, i| handle.* = try pool.insert(allocator, @intCast(i));
    for (handles[0..10]) |handle| _ = pool.remove(handle);
    for (0..15) |i| _ = try pool.insert(allocator, @intCast(100 + i));
    try std.testing.expectEqual(@as(usize, 25), pool.count());
}

test "insert does not leak under any allocation failure" {
    try std.testing.checkAllAllocationFailures(gpa, insertRemoveInsert, .{});
}
