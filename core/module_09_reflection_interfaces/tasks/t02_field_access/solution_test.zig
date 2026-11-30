const std = @import("std");
const solution = @import("solution.zig");
const Stats = solution.Stats;

test "get reads fields by name" {
    const stats: Stats = .{ .strength = 5, .level = 12 };
    try std.testing.expectEqual(@as(u16, 5), solution.get(stats, "strength"));
    try std.testing.expectEqual(@as(u16, 12), solution.get(stats, "level"));
}

test "get reads default values" {
    const stats: Stats = .{};
    try std.testing.expectEqual(@as(u16, 1), solution.get(stats, "level"));
    try std.testing.expectEqual(@as(u16, 0), solution.get(stats, "intellect"));
}

test "set writes fields by name" {
    var stats: Stats = .{};
    solution.set(&stats, "agility", 200);
    solution.set(&stats, "level", 1000);
    try std.testing.expectEqual(@as(u8, 200), stats.agility);
    try std.testing.expectEqual(@as(u16, 1000), stats.level);
    try std.testing.expectEqual(@as(u8, 0), stats.strength);
}

test "boost adds to fields by name" {
    var stats: Stats = .{ .intellect = 1 };
    solution.boost(&stats, "intellect", 2);
    try std.testing.expectEqual(@as(u8, 3), stats.intellect);
}

test "boost clamps to the field type" {
    var stats: Stats = .{ .strength = 250, .level = 65_530 };
    solution.boost(&stats, "strength", 10);
    solution.boost(&stats, "level", 10);
    try std.testing.expectEqual(@as(u8, 255), stats.strength);
    try std.testing.expectEqual(@as(u16, 65_535), stats.level);
}

test "sumIntFields adds the integer fields of Stats" {
    const stats: Stats = .{ .name = "ada", .level = 2, .strength = 3, .agility = 4, .intellect = 5 };
    try std.testing.expectEqual(@as(i64, 14), solution.sumIntFields(stats));
}

test "sumIntFields handles signed fields and skips other types" {
    const Mixed = struct { a: i8, b: bool, c: u32, d: []const u8, e: f32 };
    const value: Mixed = .{ .a = -5, .b = true, .c = 10, .d = "x", .e = 2.5 };
    try std.testing.expectEqual(@as(i64, 5), solution.sumIntFields(value));
}

test "sumIntFields of a struct without integer fields is 0" {
    const Empty = struct {};
    const Flags = struct { on: bool };
    try std.testing.expectEqual(@as(i64, 0), solution.sumIntFields(Empty{}));
    try std.testing.expectEqual(@as(i64, 0), solution.sumIntFields(Flags{ .on = true }));
}

test "highestStat finds the largest u8 field" {
    try std.testing.expectEqualStrings("intellect", solution.highestStat(.{ .strength = 1, .agility = 2, .intellect = 3 }));
    try std.testing.expectEqualStrings("strength", solution.highestStat(.{ .strength = 9, .agility = 2, .intellect = 3, .level = 500 }));
}

test "highestStat breaks ties by declaration order" {
    try std.testing.expectEqualStrings("agility", solution.highestStat(.{ .strength = 3, .agility = 9, .intellect = 9 }));
    try std.testing.expectEqualStrings("strength", solution.highestStat(.{}));
}
