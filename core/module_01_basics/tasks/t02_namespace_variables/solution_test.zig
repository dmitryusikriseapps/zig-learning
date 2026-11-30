const std = @import("std");
const solution = @import("solution.zig");

test "record returns the new total" {
    solution.reset();
    try std.testing.expectEqual(@as(u64, 5), solution.record(5));
    try std.testing.expectEqual(@as(u64, 12), solution.record(7));
}

test "record updates total, count and last" {
    solution.reset();
    _ = solution.record(10);
    _ = solution.record(20);
    _ = solution.record(3);
    try std.testing.expectEqual(@as(u64, 33), solution.total);
    try std.testing.expectEqual(@as(u32, 3), solution.count);
    try std.testing.expectEqual(@as(u32, 3), solution.last);
}

test "record accepts zero" {
    solution.reset();
    try std.testing.expectEqual(@as(u64, 0), solution.record(0));
    try std.testing.expectEqual(@as(u32, 1), solution.count);
    try std.testing.expectEqual(@as(u32, 0), solution.last);
}

test "total does not overflow past the u32 range" {
    solution.reset();
    _ = solution.record(0xFFFF_FFFF);
    try std.testing.expectEqual(@as(u64, 0x1_FFFF_FFFE), solution.record(0xFFFF_FFFF));
}

test "reset clears total and count" {
    solution.reset();
    _ = solution.record(42);
    solution.reset();
    try std.testing.expectEqual(@as(u64, 0), solution.total);
    try std.testing.expectEqual(@as(u32, 0), solution.count);
    try std.testing.expectEqual(@as(u64, 1), solution.record(1));
}
