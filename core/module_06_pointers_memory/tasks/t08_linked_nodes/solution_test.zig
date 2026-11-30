const std = @import("std");
const solution = @import("solution.zig");
const Node = solution.Node;
const List = solution.List;

fn expectValues(list: *const List, expected: []const i32) !void {
    var node = list.head;
    for (expected) |value| {
        try std.testing.expect(node != null);
        try std.testing.expectEqual(value, node.?.value);
        node = node.?.next;
    }
    try std.testing.expectEqual(@as(?*Node, null), node);
}

test "push inserts at the front" {
    var a = Node{ .value = 1 };
    var b = Node{ .value = 2 };
    var c = Node{ .value = 3 };
    var list = List{};
    list.push(&a);
    list.push(&b);
    list.push(&c);
    try expectValues(&list, &.{ 3, 2, 1 });
    try std.testing.expect(list.head.? == &c);
}

test "pop removes from the front" {
    var a = Node{ .value = 1 };
    var b = Node{ .value = 2 };
    var list = List{};
    list.push(&a);
    list.push(&b);
    const first = list.pop().?;
    try std.testing.expect(first == &b);
    try std.testing.expectEqual(@as(?*Node, null), first.next);
    try std.testing.expect(list.pop().? == &a);
    try std.testing.expectEqual(@as(?*Node, null), list.pop());
}

test "pop on an empty list returns null" {
    var list = List{};
    try std.testing.expectEqual(@as(?*Node, null), list.pop());
}

test "len and sum walk the list" {
    var a = Node{ .value = 10 };
    var b = Node{ .value = -4 };
    var c = Node{ .value = 2_147_483_647 };
    var list = List{};
    try std.testing.expectEqual(@as(usize, 0), list.len());
    try std.testing.expectEqual(@as(i64, 0), list.sum());
    list.push(&a);
    list.push(&b);
    list.push(&c);
    try std.testing.expectEqual(@as(usize, 3), list.len());
    try std.testing.expectEqual(@as(i64, 2_147_483_653), list.sum());
}

test "find returns the first matching node" {
    var a = Node{ .value = 5 };
    var b = Node{ .value = 7 };
    var c = Node{ .value = 5 };
    var list = List{};
    list.push(&a);
    list.push(&b);
    list.push(&c);
    try std.testing.expect(list.find(5).? == &c);
    try std.testing.expect(list.find(7).? == &b);
    try std.testing.expectEqual(@as(?*Node, null), list.find(8));
}

test "find result mutates the list" {
    var a = Node{ .value = 1 };
    var list = List{};
    list.push(&a);
    list.find(1).?.value = 100;
    try expectValues(&list, &.{100});
}

test "remove unlinks head, middle and tail nodes" {
    var a = Node{ .value = 1 };
    var b = Node{ .value = 2 };
    var c = Node{ .value = 3 };
    var d = Node{ .value = 4 };
    var list = List{};
    list.push(&a);
    list.push(&b);
    list.push(&c);
    list.push(&d);
    try std.testing.expect(list.remove(&c));
    try expectValues(&list, &.{ 4, 2, 1 });
    try std.testing.expectEqual(@as(?*Node, null), c.next);
    try std.testing.expect(list.remove(&d));
    try expectValues(&list, &.{ 2, 1 });
    try std.testing.expect(list.remove(&a));
    try expectValues(&list, &.{2});
}

test "remove returns false for a node not in the list" {
    var a = Node{ .value = 1 };
    var outsider = Node{ .value = 1 };
    var list = List{};
    try std.testing.expect(!list.remove(&a));
    list.push(&a);
    try std.testing.expect(!list.remove(&outsider));
    try expectValues(&list, &.{1});
}

test "reverse flips the order" {
    var a = Node{ .value = 1 };
    var b = Node{ .value = 2 };
    var c = Node{ .value = 3 };
    var list = List{};
    list.push(&a);
    list.push(&b);
    list.push(&c);
    list.reverse();
    try expectValues(&list, &.{ 1, 2, 3 });
    try std.testing.expect(list.head.? == &a);
}

test "reverse handles empty and single-node lists" {
    var list = List{};
    list.reverse();
    try std.testing.expectEqual(@as(?*Node, null), list.head);
    var a = Node{ .value = 1 };
    list.push(&a);
    list.reverse();
    try expectValues(&list, &.{1});
}
