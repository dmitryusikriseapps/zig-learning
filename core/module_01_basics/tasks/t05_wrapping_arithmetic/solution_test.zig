const std = @import("std");
const solution = @import("solution.zig");

test "nextTicket increments" {
    try std.testing.expectEqual(@as(u8, 1), solution.nextTicket(0));
    try std.testing.expectEqual(@as(u8, 255), solution.nextTicket(254));
}

test "nextTicket wraps 255 to 0" {
    try std.testing.expectEqual(@as(u8, 0), solution.nextTicket(255));
}

test "previousTicket decrements" {
    try std.testing.expectEqual(@as(u8, 0), solution.previousTicket(1));
    try std.testing.expectEqual(@as(u8, 254), solution.previousTicket(255));
}

test "previousTicket wraps 0 to 255" {
    try std.testing.expectEqual(@as(u8, 255), solution.previousTicket(0));
}

test "negate flips the sign" {
    try std.testing.expectEqual(@as(i8, -5), solution.negate(5));
    try std.testing.expectEqual(@as(i8, 127), solution.negate(-127));
    try std.testing.expectEqual(@as(i8, 0), solution.negate(0));
}

test "negate keeps -128" {
    try std.testing.expectEqual(@as(i8, -128), solution.negate(-128));
}

test "fnv1aStep mixes one byte" {
    try std.testing.expectEqual(@as(u32, 0), solution.fnv1aStep(0, 0));
    try std.testing.expectEqual(@as(u32, 0x050C_5D1F), solution.fnv1aStep(2166136261, 0));
    try std.testing.expectEqual(@as(u32, 0xE40C_292C), solution.fnv1aStep(2166136261, 'a'));
}

test "fnv1aStep wraps on overflow" {
    try std.testing.expectEqual(@as(u32, 0x1A47_E90B), solution.fnv1aStep(0x4D25_05CA, 'c'));
}

test "fnv1a3 hashes three bytes" {
    try std.testing.expectEqual(@as(u32, 0x1A47_E90B), solution.fnv1a3('a', 'b', 'c'));
}

test "fnv1a3 depends on byte order" {
    try std.testing.expect(solution.fnv1a3('a', 'b', 'c') != solution.fnv1a3('c', 'b', 'a'));
}
