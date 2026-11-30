const std = @import("std");
const solution = @import("solution.zig");

test "Pair swapped exchanges fields" {
    const pair = solution.Pair(i32){ .first = 1, .second = 2 };
    const swapped = pair.swapped();
    try std.testing.expectEqual(@as(i32, 2), swapped.first);
    try std.testing.expectEqual(@as(i32, 1), swapped.second);
}

test "Pair larger works for integers and floats" {
    try std.testing.expectEqual(@as(u8, 200), (solution.Pair(u8){ .first = 200, .second = 7 }).larger());
    try std.testing.expectEqual(@as(f64, -0.5), (solution.Pair(f64){ .first = -1.5, .second = -0.5 }).larger());
    try std.testing.expectEqual(@as(i64, 3), (solution.Pair(i64){ .first = 3, .second = 3 }).larger());
}

test "Pair eql compares both fields" {
    const P = solution.Pair(i16);
    try std.testing.expect((P{ .first = 1, .second = 2 }).eql(.{ .first = 1, .second = 2 }));
    try std.testing.expect(!(P{ .first = 1, .second = 2 }).eql(.{ .first = 2, .second = 1 }));
    try std.testing.expect(!(P{ .first = 1, .second = 2 }).eql(.{ .first = 1, .second = 3 }));
}

test "Pair instances of the same type interoperate" {
    const a = solution.Pair(u32){ .first = 4, .second = 5 };
    const b: solution.Pair(u32) = .{ .first = 5, .second = 4 };
    try std.testing.expect(a.swapped().eql(b));
}

test "Range len and contains" {
    const range = solution.Range(u32){ .start = 10, .end = 15 };
    try std.testing.expectEqual(@as(u32, 5), range.len());
    try std.testing.expect(range.contains(10));
    try std.testing.expect(range.contains(14));
    try std.testing.expect(!range.contains(15));
    try std.testing.expect(!range.contains(9));
}

test "Range empty range contains nothing" {
    const empty = solution.Range(i64){ .start = 3, .end = 3 };
    try std.testing.expectEqual(@as(i64, 0), empty.len());
    try std.testing.expect(!empty.contains(3));
}

test "Range works with floats" {
    const range = solution.Range(f64){ .start = -1.0, .end = 0.5 };
    try std.testing.expectEqual(@as(f64, 1.5), range.len());
    try std.testing.expect(range.contains(0.25));
    try std.testing.expect(!range.contains(0.5));
}

test "Range overlaps" {
    const R = solution.Range(i32);
    try std.testing.expect((R{ .start = 0, .end = 10 }).overlaps(.{ .start = 5, .end = 20 }));
    try std.testing.expect((R{ .start = 5, .end = 6 }).overlaps(.{ .start = 0, .end = 10 }));
    try std.testing.expect(!(R{ .start = 0, .end = 5 }).overlaps(.{ .start = 5, .end = 10 }));
    try std.testing.expect(!(R{ .start = -10, .end = -5 }).overlaps(.{ .start = 0, .end = 10 }));
}

test "Range empty ranges overlap nothing" {
    const R = solution.Range(i32);
    try std.testing.expect(!(R{ .start = 5, .end = 5 }).overlaps(.{ .start = 0, .end = 10 }));
    try std.testing.expect(!(R{ .start = 0, .end = 10 }).overlaps(.{ .start = 3, .end = 3 }));
}

test "Range intersection returns the shared range" {
    const R = solution.Range(i32);
    const shared = (R{ .start = 0, .end = 10 }).intersection(.{ .start = 5, .end = 20 }).?;
    try std.testing.expectEqual(@as(i32, 5), shared.start);
    try std.testing.expectEqual(@as(i32, 10), shared.end);
    const inner = (R{ .start = -3, .end = 30 }).intersection(.{ .start = 1, .end = 2 }).?;
    try std.testing.expectEqual(@as(i32, 1), inner.start);
    try std.testing.expectEqual(@as(i32, 2), inner.end);
}

test "Range intersection of disjoint ranges is null" {
    const R = solution.Range(u8);
    try std.testing.expectEqual(@as(?R, null), (R{ .start = 0, .end = 5 }).intersection(.{ .start = 5, .end = 9 }));
    try std.testing.expectEqual(@as(?R, null), (R{ .start = 4, .end = 4 }).intersection(.{ .start = 0, .end = 9 }));
}
