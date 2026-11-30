const std = @import("std");
const solution = @import("solution.zig");

const Color = enum { red, green, blue };
const Status = enum(u16) { ok = 200, created = 201, not_found = 404 };
const Opcode = enum(u8) { nop = 0, halt = 0xFF, _ };
const Single = enum { only };
const Offset = enum(i8) { far = -5, near = -3 };

test "tagCount counts named tags" {
    try std.testing.expectEqual(@as(usize, 3), solution.tagCount(Color));
    try std.testing.expectEqual(@as(usize, 3), solution.tagCount(Status));
    try std.testing.expectEqual(@as(usize, 1), solution.tagCount(Single));
}

test "tagCount ignores unnamed values" {
    try std.testing.expectEqual(@as(usize, 2), solution.tagCount(Opcode));
}

test "nameOf returns tag names" {
    try std.testing.expectEqualStrings("green", solution.nameOf(Color.green));
    try std.testing.expectEqualStrings("not_found", solution.nameOf(Status.not_found));
    try std.testing.expectEqualStrings("halt", solution.nameOf(Opcode.halt));
}

test "parse finds tags by exact name" {
    try std.testing.expectEqual(@as(?Color, .blue), solution.parse(Color, "blue"));
    try std.testing.expectEqual(@as(?Status, .created), solution.parse(Status, "created"));
}

test "parse returns null for unknown names" {
    try std.testing.expectEqual(@as(?Color, null), solution.parse(Color, "Blue"));
    try std.testing.expectEqual(@as(?Color, null), solution.parse(Color, ""));
    try std.testing.expectEqual(@as(?Color, null), solution.parse(Color, "redd"));
}

test "next steps in declaration order" {
    try std.testing.expectEqual(Color.green, solution.next(Color.red));
    try std.testing.expectEqual(Status.not_found, solution.next(Status.created));
}

test "next wraps to the first tag" {
    try std.testing.expectEqual(Color.red, solution.next(Color.blue));
    try std.testing.expectEqual(Status.ok, solution.next(Status.not_found));
    try std.testing.expectEqual(Single.only, solution.next(Single.only));
}

test "maxBacking finds the largest backing integer" {
    try std.testing.expectEqual(@as(i64, 404), solution.maxBacking(Status));
    try std.testing.expectEqual(@as(i64, 2), solution.maxBacking(Color));
    try std.testing.expectEqual(@as(i64, 255), solution.maxBacking(Opcode));
}

test "maxBacking handles negative backing integers" {
    try std.testing.expectEqual(@as(i64, -3), solution.maxBacking(Offset));
}

test "nameOrNull returns names of named values" {
    try std.testing.expectEqualStrings("nop", solution.nameOrNull(Opcode.nop).?);
    try std.testing.expectEqualStrings("blue", solution.nameOrNull(Color.blue).?);
}

test "nameOrNull returns null for unnamed values" {
    const unnamed: Opcode = @fromBackingInt(7);
    try std.testing.expectEqual(@as(?[]const u8, null), solution.nameOrNull(unnamed));
}

test "fromBacking finds named values" {
    try std.testing.expectEqual(@as(?Status, .not_found), solution.fromBacking(Status, 404));
    try std.testing.expectEqual(@as(?Offset, .far), solution.fromBacking(Offset, -5));
}

test "fromBacking returns null for missing values" {
    try std.testing.expectEqual(@as(?Status, null), solution.fromBacking(Status, 500));
    try std.testing.expectEqual(@as(?Status, null), solution.fromBacking(Status, -1));
    try std.testing.expectEqual(@as(?Color, null), solution.fromBacking(Color, 3));
    try std.testing.expectEqual(@as(?Opcode, null), solution.fromBacking(Opcode, 256));
}

test "fromBacking accepts unnamed values of non-exhaustive enums" {
    const result = solution.fromBacking(Opcode, 7) orelse return error.TestExpectedValue;
    try std.testing.expectEqual(@as(u8, 7), @backingInt(result));
}
