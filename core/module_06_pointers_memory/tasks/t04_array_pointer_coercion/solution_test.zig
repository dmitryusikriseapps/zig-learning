const std = @import("std");
const solution = @import("solution.zig");

test "sumArray sums through an array pointer" {
    const array = [4]i32{ 1, -2, 30, 400 };
    try std.testing.expectEqual(@as(i32, 429), solution.sumArray(&array));
}

test "sumArray of zeros is zero" {
    const array = [4]i32{ 0, 0, 0, 0 };
    try std.testing.expectEqual(@as(i32, 0), solution.sumArray(&array));
}

test "zeroArray clears every element" {
    var array = [8]u8{ 1, 2, 3, 4, 5, 6, 7, 8 };
    solution.zeroArray(&array);
    try std.testing.expectEqualSlices(u8, &[_]u8{ 0, 0, 0, 0, 0, 0, 0, 0 }, &array);
}

test "asSlice shares memory with the array" {
    var array = [4]i32{ 1, 2, 3, 4 };
    const slice = solution.asSlice(&array);
    try std.testing.expectEqual(@as(usize, 4), slice.len);
    try std.testing.expect(slice.ptr == &array);
    slice[3] = 40;
    try std.testing.expectEqual(@as(i32, 40), array[3]);
}

test "firstThree points into the slice" {
    const items = [_]u8{ 'a', 'b', 'c', 'd' };
    const head = solution.firstThree(&items);
    try std.testing.expectEqualSlices(u8, "abc", head);
    try std.testing.expect(@intFromPtr(head) == @intFromPtr(&items));
}

test "firstThree accepts exactly three items" {
    const items = [_]u8{ 7, 8, 9 };
    try std.testing.expectEqual([3]u8{ 7, 8, 9 }, solution.firstThree(&items).*);
}

test "dataPointer returns the slice start" {
    const items = [_]u16{ 5, 6, 7 };
    const ptr = solution.dataPointer(items[1..]);
    try std.testing.expectEqual(@as(u16, 6), ptr[0]);
    try std.testing.expectEqual(@as(u16, 7), ptr[1]);
    try std.testing.expect(ptr == @as([*]const u16, items[1..].ptr));
}

test "copyArray returns an independent copy" {
    var array = [4]i32{ 1, 2, 3, 4 };
    var copy = solution.copyArray(&array);
    array[0] = 100;
    copy[1] = 200;
    try std.testing.expectEqual([4]i32{ 1, 200, 3, 4 }, copy);
    try std.testing.expectEqual([4]i32{ 100, 2, 3, 4 }, array);
}
