const std = @import("std");
const solution = @import("solution.zig");

const Point = struct { x: i32, y: i32 };

test "new stack is empty" {
    const stack: solution.Stack(u8, 4) = .{};
    try std.testing.expect(stack.isEmpty());
    try std.testing.expect(!stack.isFull());
    try std.testing.expectEqual(@as(?u8, null), stack.peek());
    try std.testing.expectEqual(@as(usize, 0), stack.slice().len);
}

test "push and pop are last in first out" {
    var stack: solution.Stack(i32, 3) = .{};
    try stack.push(1);
    try stack.push(2);
    try stack.push(3);
    try std.testing.expectEqual(@as(?i32, 3), stack.pop());
    try std.testing.expectEqual(@as(?i32, 2), stack.pop());
    try std.testing.expectEqual(@as(?i32, 1), stack.pop());
    try std.testing.expectEqual(@as(?i32, null), stack.pop());
}

test "peek does not remove the top" {
    var stack: solution.Stack(u16, 2) = .{};
    try stack.push(7);
    try std.testing.expectEqual(@as(?u16, 7), stack.peek());
    try std.testing.expectEqual(@as(?u16, 7), stack.peek());
    try std.testing.expectEqual(@as(usize, 1), stack.slice().len);
}

test "push on a full stack returns StackFull and keeps items" {
    var stack: solution.Stack(u8, 2) = .{};
    try stack.push(1);
    try stack.push(2);
    try std.testing.expect(stack.isFull());
    try std.testing.expectError(error.StackFull, stack.push(3));
    try std.testing.expectEqualSlices(u8, &.{ 1, 2 }, stack.slice());
}

test "slice lists items from bottom to top" {
    var stack: solution.Stack(u8, 5) = .{};
    try stack.push('a');
    try stack.push('b');
    try stack.push('c');
    try std.testing.expectEqualStrings("abc", stack.slice());
}

test "clear empties the stack and allows reuse" {
    var stack: solution.Stack(u8, 2) = .{};
    try stack.push(1);
    try stack.push(2);
    stack.clear();
    try std.testing.expect(stack.isEmpty());
    try stack.push(9);
    try std.testing.expectEqual(@as(?u8, 9), stack.pop());
}

test "stack stores struct items" {
    var stack: solution.Stack(Point, 2) = .{};
    try stack.push(.{ .x = 1, .y = 2 });
    try stack.push(.{ .x = -3, .y = 4 });
    try std.testing.expectEqual(@as(?Point, .{ .x = -3, .y = 4 }), stack.pop());
    try std.testing.expectEqual(@as(?Point, .{ .x = 1, .y = 2 }), stack.peek());
}

test "zero-capacity stack is empty and full" {
    var stack: solution.Stack(u64, 0) = .{};
    try std.testing.expect(stack.isEmpty());
    try std.testing.expect(stack.isFull());
    try std.testing.expectError(error.StackFull, stack.push(1));
    try std.testing.expectEqual(@as(?u64, null), stack.pop());
}
