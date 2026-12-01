const std = @import("std");
const builtin = @import("builtin");
const solution = @import("solution.zig");

fn resolve(triple: []const u8) !std.Target {
    const query = try std.Target.Query.parse(.{ .arch_os_abi = triple });
    return std.zig.system.resolveTargetQuery(std.testing.io, query);
}

test "hostSizes matches the compilation target" {
    const sizes = solution.hostSizes();
    const target = &builtin.target;
    try std.testing.expectEqual(@as(usize, target.cTypeByteSize(.short).?), sizes.short);
    try std.testing.expectEqual(@as(usize, target.cTypeByteSize(.int).?), sizes.int);
    try std.testing.expectEqual(@as(usize, target.cTypeByteSize(.long).?), sizes.long);
    try std.testing.expectEqual(@as(usize, target.cTypeByteSize(.longlong).?), sizes.long_long);
    try std.testing.expectEqual(@as(usize, target.ptrBitWidth() / 8), sizes.pointer);
}

test "hostSizes keeps the C ordering of integer sizes" {
    const sizes = solution.hostSizes();
    try std.testing.expect(sizes.short <= sizes.int);
    try std.testing.expect(sizes.int <= sizes.long);
    try std.testing.expect(sizes.long <= sizes.long_long);
    try std.testing.expectEqual(@as(usize, 8), sizes.long_long);
}

test "toCInt converts values in range" {
    try std.testing.expectEqual(@as(c_int, 0), try solution.toCInt(0));
    try std.testing.expectEqual(@as(c_int, -42), try solution.toCInt(-42));
    try std.testing.expectEqual(@as(c_int, std.math.maxInt(c_int)), try solution.toCInt(std.math.maxInt(c_int)));
    try std.testing.expectEqual(@as(c_int, std.math.minInt(c_int)), try solution.toCInt(std.math.minInt(c_int)));
}

test "toCInt reports overflow" {
    try std.testing.expectError(error.Overflow, solution.toCInt(@as(i64, std.math.maxInt(c_int)) + 1));
    try std.testing.expectError(error.Overflow, solution.toCInt(@as(i64, std.math.minInt(c_int)) - 1));
    try std.testing.expectError(error.Overflow, solution.toCInt(std.math.maxInt(i64)));
}

test "toCULong converts values in range" {
    try std.testing.expectEqual(@as(c_ulong, 0), try solution.toCULong(0));
    try std.testing.expectEqual(@as(c_ulong, 4_000_000_000), try solution.toCULong(4_000_000_000));
    try std.testing.expectEqual(@as(c_ulong, std.math.maxInt(c_ulong)), try solution.toCULong(std.math.maxInt(c_ulong)));
}

test "toCULong reports overflow" {
    try std.testing.expectError(error.Overflow, solution.toCULong(-1));
    try std.testing.expectError(error.Overflow, solution.toCULong(@as(i128, std.math.maxInt(c_ulong)) + 1));
}

test "fitsInCLong depends on the target" {
    const linux = try resolve("x86_64-linux-gnu");
    const windows = try resolve("x86_64-windows-gnu");
    const x86 = try resolve("x86-linux-gnu");
    const big: i64 = 1 << 40;
    try std.testing.expect(solution.fitsInCLong(&linux, big));
    try std.testing.expect(!solution.fitsInCLong(&windows, big));
    try std.testing.expect(!solution.fitsInCLong(&x86, big));
    try std.testing.expect(solution.fitsInCLong(&linux, std.math.minInt(i64)));
    try std.testing.expect(solution.fitsInCLong(&windows, std.math.maxInt(i32)));
    try std.testing.expect(solution.fitsInCLong(&windows, std.math.minInt(i32)));
    try std.testing.expect(!solution.fitsInCLong(&windows, @as(i64, std.math.maxInt(i32)) + 1));
    try std.testing.expect(!solution.fitsInCLong(&windows, @as(i64, std.math.minInt(i32)) - 1));
}

test "fitsInCLong matches the compilation target" {
    const value: i64 = std.math.maxInt(i32) + 1;
    try std.testing.expectEqual(std.math.cast(c_long, value) != null, solution.fitsInCLong(&builtin.target, value));
}

test "fitsInCLong is false without a C ABI" {
    var target = try resolve("x86_64-linux-gnu");
    target.os.tag = .opengl;
    try std.testing.expect(!solution.fitsInCLong(&target, 0));
}

test "charPromotion depends on the signedness of char" {
    const x86_linux = try resolve("x86_64-linux-gnu");
    const arm_linux = try resolve("aarch64-linux-gnu");
    const arm_macos = try resolve("aarch64-macos");
    try std.testing.expectEqual(@as(?c_int, -1), solution.charPromotion(&x86_linux, 0xFF));
    try std.testing.expectEqual(@as(?c_int, 255), solution.charPromotion(&arm_linux, 0xFF));
    try std.testing.expectEqual(@as(?c_int, -1), solution.charPromotion(&arm_macos, 0xFF));
    try std.testing.expectEqual(@as(?c_int, -128), solution.charPromotion(&x86_linux, 0x80));
    try std.testing.expectEqual(@as(?c_int, 128), solution.charPromotion(&arm_linux, 0x80));
    try std.testing.expectEqual(@as(?c_int, 'A'), solution.charPromotion(&x86_linux, 'A'));
    try std.testing.expectEqual(@as(?c_int, 'A'), solution.charPromotion(&arm_linux, 'A'));
}

test "charPromotion is null without a C ABI" {
    var target = try resolve("x86_64-linux-gnu");
    target.os.tag = .opengl;
    try std.testing.expectEqual(@as(?c_int, null), solution.charPromotion(&target, 'A'));
}

test "hostCharPromotion agrees with charPromotion for the compilation target" {
    for ([_]u8{ 0, 'z', 0x7F, 0x80, 0xFF }) |byte| {
        try std.testing.expectEqual(solution.charPromotion(&builtin.target, byte).?, solution.hostCharPromotion(byte));
    }
}
