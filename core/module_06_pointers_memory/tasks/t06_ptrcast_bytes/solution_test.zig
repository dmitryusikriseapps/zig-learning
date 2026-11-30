const std = @import("std");
const builtin = @import("builtin");
const solution = @import("solution.zig");

const native = builtin.target.cpu.arch.endian();

test "writeLittle puts the least significant byte first" {
    try std.testing.expectEqual([4]u8{ 0x78, 0x56, 0x34, 0x12 }, solution.writeLittle(0x1234_5678));
    try std.testing.expectEqual([4]u8{ 0, 0, 0, 0 }, solution.writeLittle(0));
    try std.testing.expectEqual([4]u8{ 0xFF, 0xFF, 0xFF, 0xFF }, solution.writeLittle(0xFFFF_FFFF));
}

test "readBig decodes the most significant byte first" {
    try std.testing.expectEqual(@as(u32, 0x1234_5678), solution.readBig(&.{ 0x12, 0x34, 0x56, 0x78 }));
    try std.testing.expectEqual(@as(u32, 1), solution.readBig(&.{ 0, 0, 0, 1 }));
}

test "byteView aliases the integer" {
    var value: u32 = 0x1234_5678;
    const bytes = solution.byteView(&value);
    try std.testing.expectEqual(@intFromPtr(&value), @intFromPtr(bytes));
    try std.testing.expectEqual(@as(u32, 0x1234_5678), std.mem.readInt(u32, bytes, native));
    value = 0xAABB_CCDD;
    try std.testing.expectEqual(@as(u32, 0xAABB_CCDD), std.mem.readInt(u32, bytes, native));
}

test "isLittleEndian matches the target" {
    try std.testing.expectEqual(native == .little, solution.isLittleEndian());
}

test "wordAt reads both words in native order" {
    var bytes: [8]u8 align(4) = undefined;
    std.mem.writeInt(u32, bytes[0..4], 0x0102_0304, native);
    std.mem.writeInt(u32, bytes[4..8], 0xA0B0_C0D0, native);
    try std.testing.expectEqual(@as(u32, 0x0102_0304), solution.wordAt(&bytes, 0));
    try std.testing.expectEqual(@as(u32, 0xA0B0_C0D0), solution.wordAt(&bytes, 1));
}

test "wordAt sees later writes to the bytes" {
    var bytes: [8]u8 align(4) = .{ 0, 0, 0, 0, 0, 0, 0, 0 };
    try std.testing.expectEqual(@as(u32, 0), solution.wordAt(&bytes, 1));
    bytes[4] = 0xFF;
    bytes[5] = 0xFF;
    bytes[6] = 0xFF;
    bytes[7] = 0xFF;
    try std.testing.expectEqual(@as(u32, 0xFFFF_FFFF), solution.wordAt(&bytes, 1));
}

test "storeFloat writes the float bit pattern" {
    var bytes: [4]u8 align(4) = undefined;
    solution.storeFloat(&bytes, 1.0);
    try std.testing.expectEqual(@as(u32, 0x3F80_0000), std.mem.readInt(u32, &bytes, native));
    solution.storeFloat(&bytes, -0.0);
    try std.testing.expectEqual(@as(u32, 0x8000_0000), std.mem.readInt(u32, &bytes, native));
}
