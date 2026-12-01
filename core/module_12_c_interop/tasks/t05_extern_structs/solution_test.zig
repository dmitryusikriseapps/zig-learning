const std = @import("std");
const solution = @import("solution.zig");

const Point = solution.Point;
const Rect = solution.Rect;

test "area reads a struct through a pointer" {
    try std.testing.expectEqual(@as(i64, 12), solution.area(.{ .min = .{ .x = 0, .y = 0 }, .max = .{ .x = 4, .y = 3 } }));
    try std.testing.expectEqual(@as(i64, 0), solution.area(.{ .min = .{ .x = 5, .y = 5 }, .max = .{ .x = 5, .y = 9 } }));
}

test "area does not overflow 32 bits" {
    const rect: Rect = .{ .min = .{ .x = -100_000, .y = -100_000 }, .max = .{ .x = 100_000, .y = 100_000 } };
    try std.testing.expectEqual(@as(i64, 40_000_000_000), solution.area(rect));
}

test "center passes and returns structs by value" {
    try std.testing.expectEqual(Point{ .x = 2, .y = 1 }, solution.center(.{ .min = .{ .x = 0, .y = 0 }, .max = .{ .x = 4, .y = 3 } }));
    try std.testing.expectEqual(Point{ .x = -1, .y = 0 }, solution.center(.{ .min = .{ .x = -4, .y = -2 }, .max = .{ .x = 2, .y = 3 } }));
}

test "translate changes the struct in place" {
    var rect: Rect = .{ .min = .{ .x = 1, .y = 2 }, .max = .{ .x = 3, .y = 4 } };
    solution.translate(&rect, 10, -2);
    try std.testing.expectEqual(Rect{ .min = .{ .x = 11, .y = 0 }, .max = .{ .x = 13, .y = 2 } }, rect);
    solution.translate(&rect, 0, 0);
    try std.testing.expectEqual(Rect{ .min = .{ .x = 11, .y = 0 }, .max = .{ .x = 13, .y = 2 } }, rect);
}

test "makeRecord fills every field" {
    const record = solution.makeRecord(7, 123_456, "zig");
    try std.testing.expectEqual(@as(u8, 7), record.tag);
    try std.testing.expectEqual(@as(u32, 123_456), record.id);
    try std.testing.expectEqual(@as(u16, 0), record.flags);
    try std.testing.expectEqualSlices(u8, &.{ 'z', 'i', 'g', 0, 0, 0, 0, 0 }, &record.name);
}

test "makeRecord truncates long names" {
    const record = solution.makeRecord(1, 2, "abcdefghij");
    try std.testing.expectEqualSlices(u8, "abcdefg\x00", &record.name);
}

test "setFlag sets bits through a pointer" {
    var record = solution.makeRecord(0, 0, "");
    solution.setFlag(&record, 0);
    solution.setFlag(&record, 15);
    solution.setFlag(&record, 0);
    try std.testing.expectEqual(@as(u16, 0x8001), record.flags);
}

test "recordName stops at the first zero" {
    const record = solution.makeRecord(0, 0, "name");
    try std.testing.expectEqualStrings("name", solution.recordName(&record));
    const empty = solution.makeRecord(0, 0, "");
    try std.testing.expectEqualStrings("", solution.recordName(&empty));
}

test "recordName uses all bytes without a zero" {
    var record = solution.makeRecord(0, 0, "");
    record.name = "12345678".*;
    try std.testing.expectEqualStrings("12345678", solution.recordName(&record));
}

test "layoutMatchesC compares with the C layout" {
    try std.testing.expect(solution.layoutMatchesC());
    try std.testing.expectEqual(@as(usize, 20), @sizeOf(solution.Record));
}
