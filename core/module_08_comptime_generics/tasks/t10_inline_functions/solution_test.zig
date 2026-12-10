const std = @import("std");
const solution = @import("solution.zig");

/// Returns whether `value` is comptime-known at the call site. A tuple field initialized with a
/// comptime-known value is a `comptime` field and takes no space, so the tuple has size `0`.
inline fn isComptimeKnown(value: anytype) bool {
    return @sizeOf(@TypeOf(.{value})) == 0;
}

test "alignForward rounds up to the alignment" {
    var value: usize = 13;
    _ = &value;
    try std.testing.expectEqual(@as(usize, 16), solution.alignForward(value, 8));
    try std.testing.expectEqual(@as(usize, 16), solution.alignForward(value + 3, 8));
    try std.testing.expectEqual(@as(usize, 24), solution.alignForward(value + 4, 8));
    try std.testing.expectEqual(@as(usize, 4096), solution.alignForward(value + 1, 4096));
}

test "alignForward keeps zero and works with alignment one" {
    var zero: usize = 0;
    _ = &zero;
    try std.testing.expectEqual(@as(usize, 0), solution.alignForward(zero, 16));
    try std.testing.expectEqual(@as(usize, 7), solution.alignForward(zero + 7, 1));
}

test "alignForward of comptime-known arguments is comptime-known" {
    const aligned = solution.alignForward(13, 8);
    try std.testing.expect(isComptimeKnown(aligned));
    try std.testing.expectEqual(@as(usize, 16), aligned);
}

test "alignForward of a runtime argument is runtime-known" {
    var value: usize = 5;
    _ = &value;
    try std.testing.expect(!isComptimeKnown(solution.alignForward(value, 4)));
}

test "percentOf rounds down" {
    var part: u64 = 1;
    _ = &part;
    try std.testing.expectEqual(@as(u7, 33), solution.percentOf(part, 3));
    try std.testing.expectEqual(@as(u7, 66), solution.percentOf(part + 1, 3));
    try std.testing.expectEqual(@as(u7, 50), solution.percentOf(part, 2));
    try std.testing.expectEqual(@as(u7, 0), solution.percentOf(part - 1, 7));
}

test "percentOf is limited to 100 and handles a zero whole" {
    var part: u64 = 250;
    _ = &part;
    try std.testing.expectEqual(@as(u7, 100), solution.percentOf(part, 250));
    try std.testing.expectEqual(@as(u7, 100), solution.percentOf(part, 100));
    try std.testing.expectEqual(@as(u7, 0), solution.percentOf(part, 0));
}

test "percentOf of comptime-known arguments is comptime-known" {
    const percent = solution.percentOf(3, 4);
    try std.testing.expect(isComptimeKnown(percent));
    try std.testing.expectEqual(@as(u7, 75), percent);
    try std.testing.expect(isComptimeKnown(solution.percentOf(5, 0)));
}

test "filled repeats a runtime byte" {
    var byte: u8 = 'x';
    _ = &byte;
    const three = solution.filled(byte, 3);
    try std.testing.expectEqualSlices(u8, "xxx", &three);
    const none = solution.filled(byte, 0);
    try std.testing.expectEqual(@as(usize, 0), none.len);
}

test "filled of a comptime-known byte is comptime-known" {
    const dashes = solution.filled('-', 4);
    try std.testing.expect(isComptimeKnown(dashes));
    try std.testing.expectEqualSlices(u8, "----", &dashes);
}

test "reverse_table holds every reversed byte" {
    try std.testing.expectEqual(@as(u8, 0x00), solution.reverse_table[0x00]);
    try std.testing.expectEqual(@as(u8, 0x80), solution.reverse_table[0x01]);
    try std.testing.expectEqual(@as(u8, 0x01), solution.reverse_table[0x80]);
    try std.testing.expectEqual(@as(u8, 0b0011_0101), solution.reverse_table[0b1010_1100]);
    try std.testing.expectEqual(@as(u8, 0x0F), solution.reverse_table[0xF0]);
    try std.testing.expectEqual(@as(u8, 0xFF), solution.reverse_table[0xFF]);
    for (solution.reverse_table, 0..) |reversed, i| {
        try std.testing.expectEqual(@as(u8, @intCast(i)), solution.reverse_table[reversed]);
    }
}

test "reverseBits reverses bytes at runtime" {
    var byte: u8 = 0b0000_0110;
    _ = &byte;
    try std.testing.expectEqual(@as(u8, 0b0110_0000), solution.reverseBits(byte));
    try std.testing.expectEqual(@as(u8, 0b1110_1000), solution.reverseBits(byte ^ 0b0001_0001));
    try std.testing.expectEqual(@as(u8, 0x80), solution.reverseBits(1));
}

test "reverseBits reads the table once per runtime call" {
    const before = solution.table_lookups;
    _ = solution.reverseBits(0x12);
    try std.testing.expectEqual(before + 1, solution.table_lookups);
    _ = solution.reverseBits(0x12);
    _ = solution.reverseBits(0xFF);
    try std.testing.expectEqual(before + 3, solution.table_lookups);
}

test "reverseBits works through a function pointer" {
    const reverse: *const fn (u8) u8 = &solution.reverseBits;
    try std.testing.expectEqual(@as(u8, 0x40), reverse(0x02));
}
