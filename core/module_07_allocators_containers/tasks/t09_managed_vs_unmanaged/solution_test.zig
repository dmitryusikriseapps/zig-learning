const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

test "ManagedStock adds and reads quantities" {
    var stock = solution.ManagedStock.init(gpa);
    defer stock.deinit();
    try stock.add(1, 5);
    try stock.add(1, 3);
    try stock.add(2, 1);
    try std.testing.expectEqual(@as(u32, 8), stock.quantity(1));
    try std.testing.expectEqual(@as(u32, 1), stock.quantity(2));
    try std.testing.expectEqual(@as(u32, 0), stock.quantity(3));
    try std.testing.expectEqual(@as(usize, 2), stock.distinctItems());
}

test "ManagedStock adding zero changes nothing" {
    var stock = solution.ManagedStock.init(gpa);
    defer stock.deinit();
    try stock.add(9, 0);
    try std.testing.expectEqual(@as(usize, 0), stock.distinctItems());
}

test "ManagedStock take decreases and removes" {
    var stock = solution.ManagedStock.init(gpa);
    defer stock.deinit();
    try stock.add(1, 5);
    try stock.take(1, 2);
    try std.testing.expectEqual(@as(u32, 3), stock.quantity(1));
    try stock.take(1, 3);
    try std.testing.expectEqual(@as(u32, 0), stock.quantity(1));
    try std.testing.expectEqual(@as(usize, 0), stock.distinctItems());
}

test "ManagedStock take reports missing stock" {
    var stock = solution.ManagedStock.init(gpa);
    defer stock.deinit();
    try stock.add(1, 2);
    try std.testing.expectError(error.OutOfStock, stock.take(1, 3));
    try std.testing.expectError(error.OutOfStock, stock.take(2, 1));
    try std.testing.expectEqual(@as(u32, 2), stock.quantity(1));
}

test "ManagedStock add reports allocation failure" {
    var stock = solution.ManagedStock.init(std.testing.failing_allocator);
    defer stock.deinit();
    try std.testing.expectError(error.OutOfMemory, stock.add(1, 1));
    try std.testing.expectEqual(@as(usize, 0), stock.distinctItems());
}

test "UnmanagedStock adds and reads quantities" {
    var stock: solution.UnmanagedStock = .{};
    defer stock.deinit(gpa);
    try stock.add(gpa, 7, 4);
    try stock.add(gpa, 7, 6);
    try stock.add(gpa, 8, 0);
    try std.testing.expectEqual(@as(u32, 10), stock.quantity(7));
    try std.testing.expectEqual(@as(u32, 0), stock.quantity(8));
    try std.testing.expectEqual(@as(usize, 1), stock.distinctItems());
}

test "UnmanagedStock take decreases and removes" {
    var stock: solution.UnmanagedStock = .{};
    defer stock.deinit(gpa);
    try stock.add(gpa, 7, 4);
    try stock.take(7, 4);
    try std.testing.expectEqual(@as(usize, 0), stock.distinctItems());
    try stock.take(7, 0);
}

test "UnmanagedStock take reports missing stock" {
    var stock: solution.UnmanagedStock = .{};
    defer stock.deinit(gpa);
    try stock.add(gpa, 7, 4);
    try std.testing.expectError(error.OutOfStock, stock.take(7, 5));
    try std.testing.expectEqual(@as(u32, 4), stock.quantity(7));
}

test "UnmanagedStock add reports allocation failure" {
    var stock: solution.UnmanagedStock = .{};
    defer stock.deinit(std.testing.failing_allocator);
    try std.testing.expectError(error.OutOfMemory, stock.add(std.testing.failing_allocator, 1, 1));
    try std.testing.expectEqual(@as(usize, 0), stock.distinctItems());
}

test "toUnmanaged moves every item" {
    var managed = solution.ManagedStock.init(gpa);
    defer managed.deinit();
    try managed.add(1, 10);
    try managed.add(2, 20);
    var unmanaged = solution.toUnmanaged(&managed);
    defer unmanaged.deinit(gpa);
    try std.testing.expectEqual(@as(u32, 10), unmanaged.quantity(1));
    try std.testing.expectEqual(@as(u32, 20), unmanaged.quantity(2));
    try std.testing.expectEqual(@as(usize, 0), managed.distinctItems());
    try managed.add(3, 1);
    try std.testing.expectEqual(@as(u32, 1), managed.quantity(3));
}

test "toManaged moves every item" {
    var unmanaged: solution.UnmanagedStock = .{};
    defer unmanaged.deinit(gpa);
    try unmanaged.add(gpa, 5, 50);
    var managed = solution.toManaged(&unmanaged, gpa);
    defer managed.deinit();
    try std.testing.expectEqual(@as(u32, 50), managed.quantity(5));
    try managed.add(6, 60);
    try std.testing.expectEqual(@as(usize, 2), managed.distinctItems());
    try std.testing.expectEqual(@as(usize, 0), unmanaged.distinctItems());
    try unmanaged.add(gpa, 1, 1);
    try std.testing.expectEqual(@as(u32, 1), unmanaged.quantity(1));
}

test "round trip keeps every item" {
    var managed = solution.ManagedStock.init(gpa);
    defer managed.deinit();
    try managed.add(1, 1);
    var unmanaged = solution.toUnmanaged(&managed);
    var back = solution.toManaged(&unmanaged, gpa);
    defer back.deinit();
    try std.testing.expectEqual(@as(u32, 1), back.quantity(1));
}
