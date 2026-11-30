const std = @import("std");
const solution = @import("solution.zig");

test "findFirst points at the first match" {
    var items = [_]i32{ 4, 7, 7, 1 };
    const found = solution.findFirst(&items, 7);
    try std.testing.expect(found != null);
    try std.testing.expect(found.? == &items[1]);
}

test "findFirst result writes into the slice" {
    var items = [_]i32{ 4, 7, 1 };
    solution.findFirst(&items, 1).?.* = 100;
    try std.testing.expectEqualSlices(i32, &.{ 4, 7, 100 }, &items);
}

test "findFirst returns null when missing" {
    var items = [_]i32{ 4, 7, 1 };
    try std.testing.expectEqual(@as(?*i32, null), solution.findFirst(&items, 5));
    var empty = [_]i32{};
    try std.testing.expectEqual(@as(?*i32, null), solution.findFirst(&empty, 5));
}

test "findMax points at the first largest element" {
    var items = [_]i32{ -3, 9, 2, 9 };
    try std.testing.expect(solution.findMax(&items).? == &items[1]);
    var negatives = [_]i32{ -5, -1, -8 };
    try std.testing.expect(solution.findMax(&negatives).? == &negatives[1]);
}

test "findMax handles a single element" {
    var items = [_]i32{42};
    try std.testing.expect(solution.findMax(&items).? == &items[0]);
}

test "findMax returns null for an empty slice" {
    var empty = [_]i32{};
    try std.testing.expectEqual(@as(?*i32, null), solution.findMax(&empty));
}

test "replaceFirst replaces only the first match" {
    var items = [_]i32{ 1, 2, 1 };
    try std.testing.expect(solution.replaceFirst(&items, 1, 5));
    try std.testing.expectEqualSlices(i32, &.{ 5, 2, 1 }, &items);
}

test "replaceFirst leaves the slice unchanged when missing" {
    var items = [_]i32{ 1, 2, 3 };
    try std.testing.expect(!solution.replaceFirst(&items, 4, 5));
    try std.testing.expectEqualSlices(i32, &.{ 1, 2, 3 }, &items);
}

test "valueOr reads through a present pointer" {
    const value: i32 = -12;
    try std.testing.expectEqual(@as(i32, -12), solution.valueOr(&value, 0));
}

test "valueOr falls back for null" {
    try std.testing.expectEqual(@as(i32, 99), solution.valueOr(null, 99));
}

test "resetIfPresent zeroes a present value" {
    var value: i32 = 17;
    solution.resetIfPresent(&value);
    try std.testing.expectEqual(@as(i32, 0), value);
}

test "resetIfPresent ignores null" {
    solution.resetIfPresent(null);
}
