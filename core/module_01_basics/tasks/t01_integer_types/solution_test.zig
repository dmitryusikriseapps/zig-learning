const std = @import("std");
const solution = @import("solution.zig");

test "maxU3 returns 7" {
    try std.testing.expectEqual(@as(u3, 7), solution.maxU3());
}

test "minI7 returns -64" {
    try std.testing.expectEqual(@as(i7, -64), solution.minI7());
}

test "maxU48 returns all 48 bits set" {
    try std.testing.expectEqual(@as(u48, 0xFFFF_FFFF_FFFF), solution.maxU48());
}

test "minI64 returns -2^63" {
    try std.testing.expectEqual(@as(i64, -9_223_372_036_854_775_808), solution.minI64());
}

test "byteSizeOfU24 returns 4" {
    try std.testing.expectEqual(@as(usize, 4), solution.byteSizeOfU24());
}

test "bitSizeOfU24 returns 24" {
    try std.testing.expectEqual(@as(usize, 24), solution.bitSizeOfU24());
}
