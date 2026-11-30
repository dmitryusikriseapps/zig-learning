const std = @import("std");
const solution = @import("solution.zig");
const Rect = solution.Rect;

test "area multiplies the sizes" {
    try std.testing.expectEqual(@as(u64, 12), (Rect{ .x = 0, .y = 0, .width = 3, .height = 4 }).area());
    try std.testing.expectEqual(@as(u64, 0), (Rect{ .x = 5, .y = 5, .width = 0, .height = 4 }).area());
}

test "area does not overflow" {
    const r = Rect{ .x = 0, .y = 0, .width = 0xFFFF_FFFF, .height = 0xFFFF_FFFF };
    try std.testing.expectEqual(@as(u64, 0xFFFF_FFFE_0000_0001), r.area());
}

test "contains includes the top-left edge and excludes the bottom-right edge" {
    const r = Rect{ .x = -2, .y = 1, .width = 4, .height = 3 };
    try std.testing.expect(r.contains(-2, 1));
    try std.testing.expect(r.contains(1, 3));
    try std.testing.expect(!r.contains(2, 3));
    try std.testing.expect(!r.contains(1, 4));
    try std.testing.expect(!r.contains(-3, 2));
}

test "contains is false for an empty rectangle" {
    const r = Rect{ .x = 0, .y = 0, .width = 0, .height = 10 };
    try std.testing.expect(!r.contains(0, 0));
}

test "contains does not overflow at the i32 extremes" {
    const r = Rect{ .x = 2_147_483_647, .y = -2_147_483_648, .width = 0xFFFF_FFFF, .height = 1 };
    try std.testing.expect(r.contains(2_147_483_647, -2_147_483_648));
    try std.testing.expect(!r.contains(-2_147_483_648, -2_147_483_648));
}

test "intersects detects overlap" {
    const a = Rect{ .x = 0, .y = 0, .width = 4, .height = 4 };
    try std.testing.expect(a.intersects(.{ .x = 3, .y = 3, .width = 4, .height = 4 }));
    try std.testing.expect(a.intersects(.{ .x = 1, .y = 1, .width = 1, .height = 1 }));
    try std.testing.expect(!a.intersects(.{ .x = 4, .y = 0, .width = 4, .height = 4 }));
    try std.testing.expect(!a.intersects(.{ .x = -5, .y = -5, .width = 5, .height = 5 }));
}

test "intersects is false for empty rectangles" {
    const a = Rect{ .x = 0, .y = 0, .width = 4, .height = 4 };
    try std.testing.expect(!a.intersects(.{ .x = 1, .y = 1, .width = 0, .height = 2 }));
    try std.testing.expect(!(Rect{ .x = 1, .y = 1, .width = 2, .height = 0 }).intersects(a));
}

test "translate moves the corner in place" {
    var r = Rect{ .x = 1, .y = 2, .width = 3, .height = 4 };
    r.translate(-5, 10);
    try std.testing.expectEqual(Rect{ .x = -4, .y = 12, .width = 3, .height = 4 }, r);
}

test "grow expands every edge in place" {
    var r = Rect{ .x = 1, .y = 2, .width = 3, .height = 4 };
    r.grow(2);
    try std.testing.expectEqual(Rect{ .x = -1, .y = 0, .width = 7, .height = 8 }, r);
    r.grow(0);
    try std.testing.expectEqual(Rect{ .x = -1, .y = 0, .width = 7, .height = 8 }, r);
}

test "scaled returns a new rectangle" {
    const r = Rect{ .x = 1, .y = 2, .width = 3, .height = 4 };
    try std.testing.expectEqual(Rect{ .x = 1, .y = 2, .width = 6, .height = 8 }, r.scaled(2));
    try std.testing.expectEqual(Rect{ .x = 1, .y = 2, .width = 3, .height = 4 }, r);
}

test "scaled by zero collapses the sizes" {
    const r = Rect{ .x = 1, .y = 2, .width = 3, .height = 4 };
    try std.testing.expectEqual(Rect{ .x = 1, .y = 2, .width = 0, .height = 0 }, r.scaled(0));
}
