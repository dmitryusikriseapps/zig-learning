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

test "pointerTypeName builds single-item and C pointers" {
    try std.testing.expectEqualStrings("*u32", solution.pointerTypeName(.one, u32, false, null, null));
    try std.testing.expectEqualStrings("*const u32", solution.pointerTypeName(.one, u32, true, null, null));
    try std.testing.expectEqualStrings("*align(1) const u32", solution.pointerTypeName(.one, u32, true, 1, null));
    try std.testing.expectEqualStrings("[*c]u8", solution.pointerTypeName(.c, u8, false, null, null));
    try std.testing.expectEqualStrings("[*c]const u8", solution.pointerTypeName(.c, u8, true, null, null));
}

test "pointerTypeName keeps an explicit natural alignment" {
    try std.testing.expectEqualStrings("*align(4) u32", solution.pointerTypeName(.one, u32, false, 4, null));
    try std.testing.expectEqualStrings("[]align(16) const f32", solution.pointerTypeName(.slice, f32, true, 16, null));
}

test "pointerTypeName builds many-item pointers and slices with sentinels" {
    try std.testing.expectEqualStrings("[*]i16", solution.pointerTypeName(.many, i16, false, null, null));
    try std.testing.expectEqualStrings("[*:0]const u8", solution.pointerTypeName(.many, u8, true, null, 0));
    try std.testing.expectEqualStrings("[]i32", solution.pointerTypeName(.slice, i32, false, null, null));
    try std.testing.expectEqualStrings("[:0]const u8", solution.pointerTypeName(.slice, u8, true, null, 0));
    try std.testing.expectEqualStrings("[:65535]align(8) u16", solution.pointerTypeName(.slice, u16, false, 8, 0xFFFF));
}

const native = @import("builtin").cpu.arch.endian();

test "readUnaligned reads integers at any offset" {
    const bytes: [16]u8 align(8) = .{ 0xAA, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09, 0x0A, 0x0B, 0x0C, 0x0D, 0x0E, 0x0F };
    try std.testing.expectEqual(std.mem.readInt(u32, bytes[1..5], native), solution.readUnaligned(u32, &bytes, 1));
    try std.testing.expectEqual(std.mem.readInt(u16, bytes[3..5], native), solution.readUnaligned(u16, &bytes, 3));
    try std.testing.expectEqual(std.mem.readInt(u64, bytes[5..13], native), solution.readUnaligned(u64, &bytes, 5));
    try std.testing.expectEqual(std.mem.readInt(i32, bytes[12..16], native), solution.readUnaligned(i32, &bytes, 12));
    try std.testing.expectEqual(@as(u8, 0xAA), solution.readUnaligned(u8, &bytes, 0));
}

test "readUnaligned reads floats and extern structs" {
    var bytes: [16]u8 align(8) = @splat(0);
    std.mem.writeInt(u32, bytes[3..7], @bitCast(@as(f32, -1.5)), native);
    try std.testing.expectEqual(@as(f32, -1.5), solution.readUnaligned(f32, &bytes, 3));

    const Pair = extern struct { a: u16, b: u16 };
    std.mem.writeInt(u16, bytes[9..11], 0x1234, native);
    std.mem.writeInt(u16, bytes[11..13], 0xBEEF, native);
    try std.testing.expectEqual(Pair{ .a = 0x1234, .b = 0xBEEF }, solution.readUnaligned(Pair, &bytes, 9));
}

fn add(a: i32, b: i32) i32 {
    return a + b;
}

fn sub(a: i32, b: i32) i32 {
    return a - b;
}

fn mul(a: i32, b: i32) i32 {
    return a * b;
}

fn answer() u8 {
    return 42;
}

fn negate(a: i64) i64 {
    return -a;
}

fn weighted(a: f32, b: f32, c: f32) f32 {
    return a + 2 * b + 3 * c;
}

test "callTable calls the function at a runtime index" {
    const expected = [_]i32{ 9, 3, 18 };
    for (expected, 0..) |result, index| {
        try std.testing.expectEqual(@as(?i32, result), solution.callTable(i32, 2, .{ add, sub, mul }, index, .{ 6, 3 }));
    }
    try std.testing.expectEqual(@as(?i32, -3), solution.callTable(i32, 2, .{ add, sub, mul }, 1, .{ 3, 6 }));
}

test "callTable supports any arity" {
    try std.testing.expectEqual(@as(?u8, 42), solution.callTable(u8, 0, .{answer}, 0, .{}));
    try std.testing.expectEqual(@as(?i64, -7), solution.callTable(i64, 1, .{negate}, 0, .{7}));
    try std.testing.expectEqual(@as(?f32, 14), solution.callTable(f32, 3, .{weighted}, 0, .{ 1, 2, 3 }));
}

test "callTable returns null for an index out of range" {
    try std.testing.expectEqual(@as(?i32, null), solution.callTable(i32, 2, .{ add, sub, mul }, 3, .{ 6, 3 }));
    try std.testing.expectEqual(@as(?i32, null), solution.callTable(i32, 2, .{ add, sub, mul }, std.math.maxInt(usize), .{ 6, 3 }));
    try std.testing.expectEqual(@as(?i64, null), solution.callTable(i64, 1, .{}, 0, .{7}));
}
