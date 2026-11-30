const std = @import("std");
const solution = @import("solution.zig");

test "naturalAlignments matches the primitive types" {
    try std.testing.expectEqual([4]usize{ 1, 2, 4, 8 }, solution.naturalAlignments());
}

test "alignUp rounds up to the boundary" {
    try std.testing.expectEqual(@as(usize, 16), solution.alignUp(13, 8));
    try std.testing.expectEqual(@as(usize, 8), solution.alignUp(1, 8));
    try std.testing.expectEqual(@as(usize, 4096), solution.alignUp(4095, 4096));
}

test "alignUp keeps aligned addresses" {
    try std.testing.expectEqual(@as(usize, 0), solution.alignUp(0, 8));
    try std.testing.expectEqual(@as(usize, 16), solution.alignUp(16, 8));
    try std.testing.expectEqual(@as(usize, 13), solution.alignUp(13, 1));
}

test "paddingFor returns the missing bytes" {
    try std.testing.expectEqual(@as(usize, 3), solution.paddingFor(13, 8));
    try std.testing.expectEqual(@as(usize, 1), solution.paddingFor(15, 16));
}

test "paddingFor is zero for aligned addresses" {
    try std.testing.expectEqual(@as(usize, 0), solution.paddingFor(64, 16));
    try std.testing.expectEqual(@as(usize, 0), solution.paddingFor(7, 1));
}

test "isAddressAligned checks element addresses" {
    var buffer: [32]u8 align(16) = undefined;
    try std.testing.expect(solution.isAddressAligned(&buffer[0], 16));
    try std.testing.expect(solution.isAddressAligned(&buffer[4], 4));
    try std.testing.expect(!solution.isAddressAligned(&buffer[4], 8));
    try std.testing.expect(!solution.isAddressAligned(&buffer[1], 2));
    try std.testing.expect(solution.isAddressAligned(&buffer[1], 1));
}

test "firstAlignedIndex skips unaligned elements" {
    var buffer: [32]u8 align(16) = undefined;
    try std.testing.expectEqual(@as(usize, 0), solution.firstAlignedIndex(buffer[0..], 16));
    try std.testing.expectEqual(@as(usize, 15), solution.firstAlignedIndex(buffer[1..], 16));
    try std.testing.expectEqual(@as(usize, 1), solution.firstAlignedIndex(buffer[3..], 4));
}

test "firstAlignedIndex returns len when nothing is aligned" {
    var buffer: [32]u8 align(16) = undefined;
    try std.testing.expectEqual(@as(usize, 7), solution.firstAlignedIndex(buffer[1..8], 16));
    try std.testing.expectEqual(@as(usize, 0), solution.firstAlignedIndex(buffer[0..0], 16));
}
