const std = @import("std");
const solution = @import("solution.zig");

test "signExtend reads narrow signed fields" {
    try std.testing.expectEqual(@as(i64, -1), solution.signExtend(4, 0xF));
    try std.testing.expectEqual(@as(i64, 7), solution.signExtend(4, 0x7));
    try std.testing.expectEqual(@as(i64, -8), solution.signExtend(4, 0x8));
    try std.testing.expectEqual(@as(i64, -2048), solution.signExtend(12, 0x800));
    try std.testing.expectEqual(@as(i64, 2047), solution.signExtend(12, 0x7FF));
}

test "signExtend ignores higher bits" {
    try std.testing.expectEqual(@as(i64, 5), solution.signExtend(4, 0xFFFF_FFF5));
    try std.testing.expectEqual(@as(i64, -1), solution.signExtend(1, 1));
    try std.testing.expectEqual(@as(i64, 0), solution.signExtend(1, 2));
}

test "signExtend with 64 bits reinterprets the whole word" {
    try std.testing.expectEqual(@as(i64, -1), solution.signExtend(64, std.math.maxInt(u64)));
    try std.testing.expectEqual(@as(i64, std.math.maxInt(i64)), solution.signExtend(64, std.math.maxInt(i64)));
}

test "fitsIn checks unsigned ranges" {
    try std.testing.expect(solution.fitsIn(.unsigned, 8, 255));
    try std.testing.expect(!solution.fitsIn(.unsigned, 8, 256));
    try std.testing.expect(!solution.fitsIn(.unsigned, 8, -1));
    try std.testing.expect(solution.fitsIn(.unsigned, 0, 0));
    try std.testing.expect(!solution.fitsIn(.unsigned, 0, 1));
    try std.testing.expect(solution.fitsIn(.unsigned, 100, std.math.maxInt(u100)));
    try std.testing.expect(!solution.fitsIn(.unsigned, 100, std.math.maxInt(u100) + 1));
    try std.testing.expect(solution.fitsIn(.unsigned, 127, std.math.maxInt(i128)));
}

test "fitsIn checks signed ranges" {
    try std.testing.expect(solution.fitsIn(.signed, 8, -128));
    try std.testing.expect(!solution.fitsIn(.signed, 8, -129));
    try std.testing.expect(solution.fitsIn(.signed, 8, 127));
    try std.testing.expect(!solution.fitsIn(.signed, 8, 128));
    try std.testing.expect(solution.fitsIn(.signed, 1, -1));
    try std.testing.expect(!solution.fitsIn(.signed, 1, 1));
    try std.testing.expect(solution.fitsIn(.signed, 128, std.math.minInt(i128)));
}

test "packedSize is the size of the backing integer" {
    try std.testing.expectEqual(@as(usize, 1), solution.packedSize(&.{ 3, 5 }));
    try std.testing.expectEqual(@as(usize, 1), solution.packedSize(&.{1}));
    try std.testing.expectEqual(@as(usize, 2), solution.packedSize(&.{ 8, 8 }));
    try std.testing.expectEqual(@as(usize, @sizeOf(u17)), solution.packedSize(&.{ 9, 8 }));
    try std.testing.expectEqual(@as(usize, 8), solution.packedSize(&.{ 32, 32 }));
}

test "pack places fields from the lowest bits" {
    try std.testing.expectEqual(@as(u64, 0b11111_101), try solution.pack(&.{ 3, 5 }, .{ 0b101, 0b11111 }));
    try std.testing.expectEqual(@as(u64, 0x00FF_1234), try solution.pack(&.{ 16, 8, 8 }, .{ 0x1234, 0xFF, 0 }));
    try std.testing.expectEqual(@as(u64, 1 << 63), try solution.pack(&.{ 63, 1 }, .{ 0, 1 }));
    try std.testing.expectEqual(@as(u64, std.math.maxInt(u64)), try solution.pack(&.{64}, .{std.math.maxInt(u64)}));
}

test "pack rejects values wider than their field" {
    try std.testing.expectError(error.ValueTooWide, solution.pack(&.{ 3, 5 }, .{ 8, 0 }));
    try std.testing.expectError(error.ValueTooWide, solution.pack(&.{ 3, 5 }, .{ 0, 32 }));
    try std.testing.expectError(error.ValueTooWide, solution.pack(&.{1}, .{2}));
}

test "unpack is the inverse of pack" {
    const widths = [_]u16{ 7, 1, 20, 4 };
    const values = [_]u64{ 100, 1, 0xABCDE, 9 };
    const word = try solution.pack(&widths, values);
    try std.testing.expectEqual(values, solution.unpack(&widths, word));
}

test "unpack ignores bits above the fields" {
    try std.testing.expectEqual([2]u64{ 0b101, 0b11111 }, solution.unpack(&.{ 3, 5 }, 0xFFFF_FF00 | 0b11111_101));
    try std.testing.expectEqual([1]u64{1}, solution.unpack(&.{1}, 0xFF));
}

const names = [_][]const u8{ "ok", "not_found", "teapot" };
const codes = [_]u16{ 200, 404, 418 };

test "tagValue looks up tag values by name" {
    try std.testing.expectEqual(@as(?u16, 200), solution.tagValue(&names, &codes, "ok"));
    try std.testing.expectEqual(@as(?u16, 404), solution.tagValue(&names, &codes, "not_found"));
    try std.testing.expectEqual(@as(?u16, 418), solution.tagValue(&names, &codes, "teapot"));
}

test "tagValue returns null for unknown names" {
    try std.testing.expectEqual(@as(?u16, null), solution.tagValue(&names, &codes, "OK"));
    try std.testing.expectEqual(@as(?u16, null), solution.tagValue(&names, &codes, ""));
    try std.testing.expectEqual(@as(?u16, null), solution.tagValue(&.{"only"}, &.{7}, "ok"));
    try std.testing.expectEqual(@as(?u16, 7), solution.tagValue(&.{"only"}, &.{ 7, 8 }, "only"));
}

test "reinterpret views the same bytes as another type" {
    try std.testing.expectEqual(@as(u32, 0x3F80_0000), solution.reinterpret(f32, u32, 1.0));
    try std.testing.expectEqual(@as(f64, -2.0), solution.reinterpret(u64, f64, 0xC000_0000_0000_0000));
    const bytes = solution.reinterpret(u32, [4]u8, 0x1122_3344);
    try std.testing.expectEqual(@as(u32, 0x1122_3344), std.mem.readInt(u32, &bytes, @import("builtin").cpu.arch.endian()));
    try std.testing.expectEqual(@as(i16, -1), solution.reinterpret(u16, i16, 0xFFFF));
}

test "splitAt returns both halves as a tuple" {
    const items = [_]u8{ 1, 2, 3, 4, 5 };
    const left, const right = solution.splitAt(u8, &items, 2);
    try std.testing.expectEqualSlices(u8, &.{ 1, 2 }, left);
    try std.testing.expectEqualSlices(u8, &.{ 3, 4, 5 }, right);
    const parts = solution.splitAt(u8, &items, 0);
    try std.testing.expectEqual(@as(usize, 0), parts[0].len);
    try std.testing.expectEqual(@as(usize, 5), parts[1].len);
}

test "splitAt limits the index to the length" {
    const items = [_]i32{ 7, 8 };
    const left, const right = solution.splitAt(i32, &items, 10);
    try std.testing.expectEqualSlices(i32, &.{ 7, 8 }, left);
    try std.testing.expectEqual(@as(usize, 0), right.len);
    const empty_left, const empty_right = solution.splitAt(i32, &.{}, 1);
    try std.testing.expectEqual(@as(usize, 0), empty_left.len + empty_right.len);
}
