const std = @import("std");
const solution = @import("solution.zig");

const Versioned = struct {
    pub const version: u32 = 7;
};

const PrivateVersion = struct {
    const version: u32 = 9;
};

const Plain = struct {
    value: u8 = 0,
};

const Named = struct {
    name: []const u8,

    pub fn describe(self: Named) []const u8 {
        return self.name;
    }
};

const WithId = struct {
    id: u32,
};

const WithGetter = struct {
    raw: u64,

    pub fn getId(self: WithGetter) u64 {
        return self.raw * 10;
    }
};

const WithBoth = struct {
    id: u8,

    pub fn getId(_: WithBoth) u64 {
        return 999;
    }
};

test "hasFieldNamed finds struct fields only" {
    try std.testing.expect(solution.hasFieldNamed(Plain, "value"));
    try std.testing.expect(!solution.hasFieldNamed(Plain, "missing"));
    try std.testing.expect(!solution.hasFieldNamed(Versioned, "version"));
}

test "hasFieldNamed finds union and enum fields" {
    try std.testing.expect(solution.hasFieldNamed(union { a: u8, b: bool }, "b"));
    try std.testing.expect(solution.hasFieldNamed(enum { red, green }, "green"));
    try std.testing.expect(!solution.hasFieldNamed(enum { red, green }, "blue"));
}

test "versionOf reads a public declaration" {
    try std.testing.expectEqual(@as(u32, 7), solution.versionOf(Versioned));
}

test "versionOf ignores private and missing declarations" {
    try std.testing.expectEqual(@as(u32, 0), solution.versionOf(PrivateVersion));
    try std.testing.expectEqual(@as(u32, 0), solution.versionOf(Plain));
}

test "describe calls describe when present" {
    try std.testing.expectEqualStrings("widget", solution.describe(Named{ .name = "widget" }));
}

test "describe falls back to unknown" {
    try std.testing.expectEqualStrings("unknown", solution.describe(Plain{}));
    try std.testing.expectEqualStrings("unknown", solution.describe(WithId{ .id = 1 }));
}

test "idOf reads the id field" {
    try std.testing.expectEqual(@as(?u64, 42), solution.idOf(WithId{ .id = 42 }));
}

test "idOf calls getId when there is no id field" {
    try std.testing.expectEqual(@as(?u64, 50), solution.idOf(WithGetter{ .raw = 5 }));
}

test "idOf prefers the id field over getId" {
    try std.testing.expectEqual(@as(?u64, 3), solution.idOf(WithBoth{ .id = 3 }));
}

test "idOf returns null without an id" {
    try std.testing.expectEqual(@as(?u64, null), solution.idOf(Plain{}));
}

test "copyCommonFields copies matching fields" {
    const Source = struct { x: i32, y: i32, label: []const u8 };
    const Target = struct { x: i32 = 0, y: i32 = 0, z: i32 = 0 };
    var target: Target = .{ .z = 9 };
    const copied = solution.copyCommonFields(&target, Source{ .x = 1, .y = 2, .label = "p" });
    try std.testing.expectEqual(@as(usize, 2), copied);
    try std.testing.expectEqual(Target{ .x = 1, .y = 2, .z = 9 }, target);
}

test "copyCommonFields skips fields with a different type" {
    const Source = struct { x: i64, y: i32 };
    const Target = struct { x: i32 = 5, y: i32 = 0 };
    var target: Target = .{};
    try std.testing.expectEqual(@as(usize, 1), solution.copyCommonFields(&target, Source{ .x = 1, .y = 2 }));
    try std.testing.expectEqual(Target{ .x = 5, .y = 2 }, target);
}

test "copyCommonFields copies nothing without common fields" {
    const Source = struct { a: u8 };
    var target: Plain = .{ .value = 4 };
    try std.testing.expectEqual(@as(usize, 0), solution.copyCommonFields(&target, Source{ .a = 1 }));
    try std.testing.expectEqual(@as(u8, 4), target.value);
}
