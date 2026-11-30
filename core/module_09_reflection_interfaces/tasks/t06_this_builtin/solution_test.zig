const std = @import("std");
const solution = @import("solution.zig");

const IntRange = solution.Interval(i32);
const FloatRange = solution.Interval(f64);
const Link = solution.Chain(u8);

test "Interval.init orders its endpoints" {
    try std.testing.expectEqual(IntRange{ .lo = 1, .hi = 3 }, IntRange.init(3, 1));
    try std.testing.expectEqual(IntRange{ .lo = -2, .hi = 5 }, IntRange.init(-2, 5));
    try std.testing.expectEqual(IntRange{ .lo = 4, .hi = 4 }, IntRange.init(4, 4));
}

test "Interval.width measures the span" {
    try std.testing.expectEqual(@as(i32, 7), IntRange.init(5, -2).width());
    try std.testing.expectEqual(@as(i32, 0), IntRange.init(4, 4).width());
    try std.testing.expectEqual(@as(f64, 1.5), FloatRange.init(0.5, 2.0).width());
}

test "Interval.contains includes both endpoints" {
    const range = IntRange.init(1, 5);
    try std.testing.expect(range.contains(1));
    try std.testing.expect(range.contains(3));
    try std.testing.expect(range.contains(5));
    try std.testing.expect(!range.contains(0));
    try std.testing.expect(!range.contains(6));
}

test "Interval.intersect returns the overlap" {
    try std.testing.expectEqual(@as(?IntRange, IntRange.init(3, 5)), IntRange.init(1, 5).intersect(IntRange.init(3, 9)));
    try std.testing.expectEqual(@as(?IntRange, IntRange.init(2, 3)), IntRange.init(0, 10).intersect(IntRange.init(2, 3)));
}

test "Interval.intersect treats a shared endpoint as overlap" {
    try std.testing.expectEqual(@as(?IntRange, IntRange.init(5, 5)), IntRange.init(1, 5).intersect(IntRange.init(5, 8)));
}

test "Interval.intersect returns null for disjoint intervals" {
    try std.testing.expectEqual(@as(?IntRange, null), IntRange.init(1, 4).intersect(IntRange.init(5, 8)));
    try std.testing.expectEqual(@as(?FloatRange, null), FloatRange.init(0, 0.5).intersect(FloatRange.init(0.75, 1)));
}

test "Interval.hull covers both intervals" {
    try std.testing.expectEqual(IntRange.init(-3, 9), IntRange.init(1, 5).hull(IntRange.init(-3, 9)));
    try std.testing.expectEqual(IntRange.init(1, 8), IntRange.init(1, 2).hull(IntRange.init(7, 8)));
}

test "Chain.len counts links" {
    const c: Link = .{ .value = 3 };
    const b: Link = .{ .value = 2, .next = &c };
    const a: Link = .{ .value = 1, .next = &b };
    try std.testing.expectEqual(@as(usize, 3), a.len());
    try std.testing.expectEqual(@as(usize, 2), b.len());
    try std.testing.expectEqual(@as(usize, 1), c.len());
}

test "Chain.last returns the final value" {
    const c: Link = .{ .value = 30 };
    const b: Link = .{ .value = 20, .next = &c };
    const a: Link = .{ .value = 10, .next = &b };
    try std.testing.expectEqual(@as(u8, 30), a.last());
    try std.testing.expectEqual(@as(u8, 30), c.last());
}

test "Chain.find returns the first matching link" {
    const d: Link = .{ .value = 7 };
    const c: Link = .{ .value = 9, .next = &d };
    const b: Link = .{ .value = 7, .next = &c };
    const a: Link = .{ .value = 1, .next = &b };
    try std.testing.expectEqual(@as(?*const Link, &b), a.find(7));
    try std.testing.expectEqual(@as(?*const Link, &a), a.find(1));
    try std.testing.expectEqual(@as(?*const Link, &d), c.find(7));
}

test "Chain.find returns null without a match" {
    const b: Link = .{ .value = 2 };
    const a: Link = .{ .value = 1, .next = &b };
    try std.testing.expectEqual(@as(?*const Link, null), a.find(3));
    try std.testing.expectEqual(@as(?*const Link, null), b.find(1));
}
