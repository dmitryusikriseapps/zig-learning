const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;

fn buildDiamond(graph: *solution.Graph) !void {
    try graph.addEdge(gpa, 1, 2);
    try graph.addEdge(gpa, 1, 3);
    try graph.addEdge(gpa, 2, 4);
    try graph.addEdge(gpa, 3, 4);
}

test "addEdge records neighbours in insertion order" {
    var graph: solution.Graph = .{};
    defer graph.deinit(gpa);
    try graph.addEdge(gpa, 1, 3);
    try graph.addEdge(gpa, 1, 2);
    try graph.addEdge(gpa, 2, 1);
    try std.testing.expectEqualSlices(u32, &.{ 3, 2 }, graph.neighbors(1));
    try std.testing.expectEqualSlices(u32, &.{1}, graph.neighbors(2));
    try std.testing.expectEqual(@as(usize, 3), graph.edgeCount());
}

test "addEdge ignores duplicate edges" {
    var graph: solution.Graph = .{};
    defer graph.deinit(gpa);
    try graph.addEdge(gpa, 1, 2);
    try graph.addEdge(gpa, 1, 2);
    try std.testing.expectEqualSlices(u32, &.{2}, graph.neighbors(1));
    try std.testing.expectEqual(@as(usize, 1), graph.edgeCount());
}

test "addEdge allows self loops" {
    var graph: solution.Graph = .{};
    defer graph.deinit(gpa);
    try graph.addEdge(gpa, 7, 7);
    try std.testing.expectEqualSlices(u32, &.{7}, graph.neighbors(7));
}

test "neighbors of an unknown node is empty" {
    var graph: solution.Graph = .{};
    defer graph.deinit(gpa);
    try buildDiamond(&graph);
    try std.testing.expectEqual(@as(usize, 0), graph.neighbors(4).len);
    try std.testing.expectEqual(@as(usize, 0), graph.neighbors(99).len);
}

test "edgeCount of an empty graph is zero" {
    var graph: solution.Graph = .{};
    defer graph.deinit(gpa);
    try std.testing.expectEqual(@as(usize, 0), graph.edgeCount());
}

test "addEdge leaves the graph unchanged on failure" {
    var fail_index: usize = 0;
    while (fail_index < 2) : (fail_index += 1) {
        var failing = std.testing.FailingAllocator.init(gpa, .{ .fail_index = fail_index });
        const allocator = failing.allocator();
        var graph: solution.Graph = .{};
        try std.testing.expectError(error.OutOfMemory, graph.addEdge(allocator, 5, 6));
        try std.testing.expectEqual(@as(usize, 0), graph.neighbors(5).len);
        try std.testing.expectEqual(@as(usize, 0), graph.edgeCount());
        graph.deinit(allocator);
        try std.testing.expectEqual(failing.allocated_bytes, failing.freed_bytes);
    }
}

test "removeNode removes outgoing and incoming edges" {
    var graph: solution.Graph = .{};
    defer graph.deinit(gpa);
    try buildDiamond(&graph);
    try graph.addEdge(gpa, 4, 1);
    graph.removeNode(gpa, 2);
    try std.testing.expectEqualSlices(u32, &.{3}, graph.neighbors(1));
    try std.testing.expectEqual(@as(usize, 0), graph.neighbors(2).len);
    try std.testing.expectEqual(@as(usize, 3), graph.edgeCount());
}

test "removeNode keeps neighbour order" {
    var graph: solution.Graph = .{};
    defer graph.deinit(gpa);
    try graph.addEdge(gpa, 1, 5);
    try graph.addEdge(gpa, 1, 6);
    try graph.addEdge(gpa, 1, 7);
    graph.removeNode(gpa, 6);
    try std.testing.expectEqualSlices(u32, &.{ 5, 7 }, graph.neighbors(1));
}

test "removeNode of an unknown node changes nothing" {
    var graph: solution.Graph = .{};
    defer graph.deinit(gpa);
    try buildDiamond(&graph);
    graph.removeNode(gpa, 42);
    try std.testing.expectEqual(@as(usize, 4), graph.edgeCount());
}

test "reachableCount follows edges" {
    var graph: solution.Graph = .{};
    defer graph.deinit(gpa);
    try buildDiamond(&graph);
    try std.testing.expectEqual(@as(usize, 4), try graph.reachableCount(gpa, 1));
    try std.testing.expectEqual(@as(usize, 2), try graph.reachableCount(gpa, 2));
    try std.testing.expectEqual(@as(usize, 1), try graph.reachableCount(gpa, 4));
}

test "reachableCount handles cycles" {
    var graph: solution.Graph = .{};
    defer graph.deinit(gpa);
    try graph.addEdge(gpa, 1, 2);
    try graph.addEdge(gpa, 2, 3);
    try graph.addEdge(gpa, 3, 1);
    try graph.addEdge(gpa, 3, 3);
    try std.testing.expectEqual(@as(usize, 3), try graph.reachableCount(gpa, 2));
}

test "reachableCount of an isolated node is one" {
    var graph: solution.Graph = .{};
    defer graph.deinit(gpa);
    try std.testing.expectEqual(@as(usize, 1), try graph.reachableCount(gpa, 9));
}

test "reachableCount reports allocation failure" {
    var graph: solution.Graph = .{};
    defer graph.deinit(gpa);
    try buildDiamond(&graph);
    try std.testing.expectError(error.OutOfMemory, graph.reachableCount(std.testing.failing_allocator, 1));
}
