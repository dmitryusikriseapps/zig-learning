const std = @import("std");
const solution = @import("solution.zig");

const max_u32: u32 = 0xFFFF_FFFF;
const max_u64: u64 = 0xFFFF_FFFF_FFFF_FFFF;
const two_pow_64: u128 = 1 << 64;

test "addOverflows detects u32 overflow" {
    try std.testing.expect(!solution.addOverflows(1, 2));
    try std.testing.expect(!solution.addOverflows(max_u32, 0));
    try std.testing.expect(solution.addOverflows(max_u32, 1));
    try std.testing.expect(solution.addOverflows(max_u32, max_u32));
}

test "mulOverflows detects i32 overflow" {
    try std.testing.expect(!solution.mulOverflows(46_340, 46_340));
    try std.testing.expect(solution.mulOverflows(46_341, 46_341));
    try std.testing.expect(solution.mulOverflows(65_536, 65_536));
    try std.testing.expect(!solution.mulOverflows(0, -2_147_483_648));
}

test "mulOverflows handles the asymmetric i32 range" {
    try std.testing.expect(!solution.mulOverflows(-65_536, 32_768));
    try std.testing.expect(solution.mulOverflows(65_536, 32_768));
    try std.testing.expect(solution.mulOverflows(-2_147_483_648, -1));
}

test "shlOverflows detects lost bits" {
    try std.testing.expect(!solution.shlOverflows(1, 7));
    try std.testing.expect(!solution.shlOverflows(0, 7));
    try std.testing.expect(!solution.shlOverflows(0xFF, 0));
    try std.testing.expect(solution.shlOverflows(0b11, 7));
    try std.testing.expect(solution.shlOverflows(0x80, 1));
}

test "carryOut without carry in" {
    try std.testing.expectEqual(@as(u1, 0), solution.carryOut(0, 0, 0));
    try std.testing.expectEqual(@as(u1, 0), solution.carryOut(max_u64, 0, 0));
    try std.testing.expectEqual(@as(u1, 1), solution.carryOut(max_u64, 1, 0));
}

test "carryOut with carry in" {
    try std.testing.expectEqual(@as(u1, 0), solution.carryOut(1, 2, 1));
    try std.testing.expectEqual(@as(u1, 1), solution.carryOut(max_u64, 0, 1));
    try std.testing.expectEqual(@as(u1, 1), solution.carryOut(max_u64, max_u64, 1));
}

test "add128 adds without carry" {
    try std.testing.expectEqual(@as(u128, 3), solution.add128(0, 1, 0, 2));
    try std.testing.expectEqual(3 * two_pow_64, solution.add128(1, 0, 2, 0));
}

test "add128 carries from the low half" {
    try std.testing.expectEqual(two_pow_64, solution.add128(0, max_u64, 0, 1));
    try std.testing.expectEqual(2 * two_pow_64 + (max_u64 - 1), solution.add128(0, max_u64, 1, max_u64));
}

test "add128 wraps modulo 2^128" {
    try std.testing.expectEqual(@as(u128, 0), solution.add128(max_u64, max_u64, 0, 1));
    try std.testing.expectEqual(@as(u128, 5), solution.add128(max_u64, max_u64, 0, 6));
}
