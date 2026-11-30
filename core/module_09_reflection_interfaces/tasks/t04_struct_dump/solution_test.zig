const std = @import("std");
const solution = @import("solution.zig");

const Point = struct { x: i32, y: i32 };

const Profile = struct {
    name: []const u8,
    active: bool,
    level: u8,
    mode: enum { fast, slow },
    parent: ?u32,
};

test "fieldNameAt returns names in declaration order" {
    try std.testing.expectEqualStrings("x", solution.fieldNameAt(Point, 0).?);
    try std.testing.expectEqualStrings("y", solution.fieldNameAt(Point, 1).?);
    try std.testing.expectEqualStrings("parent", solution.fieldNameAt(Profile, 4).?);
}

test "fieldNameAt returns null out of range" {
    try std.testing.expectEqual(@as(?[]const u8, null), solution.fieldNameAt(Point, 2));
    try std.testing.expectEqual(@as(?[]const u8, null), solution.fieldNameAt(struct {}, 0));
}

test "dump writes integer fields" {
    var buffer: [64]u8 = undefined;
    try std.testing.expectEqualStrings("x=3 y=-4", try solution.dump(Point{ .x = 3, .y = -4 }, &buffer));
    try std.testing.expectEqualStrings("x=0 y=10", try solution.dump(Point{ .x = 0, .y = 10 }, &buffer));
}

test "dump writes strings, bools, enums and optionals" {
    var buffer: [128]u8 = undefined;
    const profile: Profile = .{ .name = "ada", .active = true, .level = 7, .mode = .slow, .parent = null };
    try std.testing.expectEqualStrings(
        "name=ada active=true level=7 mode=slow parent=null",
        try solution.dump(profile, &buffer),
    );
}

test "dump writes optional payloads" {
    var buffer: [128]u8 = undefined;
    const profile: Profile = .{ .name = "", .active = false, .level = 0, .mode = .fast, .parent = 12 };
    try std.testing.expectEqualStrings(
        "name= active=false level=0 mode=fast parent=12",
        try solution.dump(profile, &buffer),
    );
}

test "dump writes integer extremes" {
    const Extremes = struct { a: i8, b: u64, c: i64 };
    var buffer: [128]u8 = undefined;
    const value: Extremes = .{ .a = -128, .b = 18_446_744_073_709_551_615, .c = -9_223_372_036_854_775_808 };
    try std.testing.expectEqualStrings(
        "a=-128 b=18446744073709551615 c=-9223372036854775808",
        try solution.dump(value, &buffer),
    );
}

test "dump of an empty struct is empty" {
    var buffer: [8]u8 = undefined;
    try std.testing.expectEqualStrings("", try solution.dump(struct {}{}, &buffer));
}

test "dump fills an exactly sized buffer" {
    var buffer: [8]u8 = undefined;
    try std.testing.expectEqualStrings("x=3 y=-4", try solution.dump(Point{ .x = 3, .y = -4 }, &buffer));
}

test "dump returns NoSpaceLeft when the buffer is too small" {
    var buffer: [7]u8 = undefined;
    try std.testing.expectError(error.NoSpaceLeft, solution.dump(Point{ .x = 3, .y = -4 }, &buffer));
    var empty: [0]u8 = .{};
    try std.testing.expectError(error.NoSpaceLeft, solution.dump(Point{ .x = 1, .y = 2 }, &empty));
}
