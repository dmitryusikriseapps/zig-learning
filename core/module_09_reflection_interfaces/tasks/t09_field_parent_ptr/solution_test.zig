const std = @import("std");
const solution = @import("solution.zig");
const Job = solution.Job;

test "push and pop work in LIFO order" {
    var list: solution.List = .{};
    var a: Job = .{ .name = "a", .priority = 1 };
    var b: Job = .{ .name = "b", .priority = 2 };
    list.push(&a.node);
    list.push(&b.node);
    try std.testing.expectEqual(@as(?*solution.Node, &b.node), list.pop());
    try std.testing.expectEqual(@as(?*solution.Node, &a.node), list.pop());
}

test "pop on an empty list returns null" {
    var list: solution.List = .{};
    try std.testing.expectEqual(@as(?*solution.Node, null), list.pop());
}

test "len counts nodes" {
    var list: solution.List = .{};
    try std.testing.expectEqual(@as(usize, 0), list.len());
    var a: Job = .{ .name = "a", .priority = 1 };
    var b: Job = .{ .name = "b", .priority = 2 };
    list.push(&a.node);
    list.push(&b.node);
    try std.testing.expectEqual(@as(usize, 2), list.len());
    _ = list.pop();
    try std.testing.expectEqual(@as(usize, 1), list.len());
}

test "fromNode recovers the job" {
    var job: Job = .{ .name = "build", .priority = 7 };
    const recovered = Job.fromNode(&job.node);
    try std.testing.expectEqual(&job, recovered);
    try std.testing.expectEqualStrings("build", recovered.name);
}

test "fromNode recovers jobs popped from a list" {
    var list: solution.List = .{};
    var a: Job = .{ .name = "a", .priority = 1 };
    var b: Job = .{ .name = "b", .priority = 2 };
    list.push(&a.node);
    list.push(&b.node);
    try std.testing.expectEqualStrings("b", Job.fromNode(list.pop().?).name);
    try std.testing.expectEqualStrings("a", Job.fromNode(list.pop().?).name);
}

test "highestPriority finds the top job" {
    var list: solution.List = .{};
    var a: Job = .{ .name = "a", .priority = 3 };
    var b: Job = .{ .name = "b", .priority = 9 };
    var c: Job = .{ .name = "c", .priority = 1 };
    list.push(&a.node);
    list.push(&b.node);
    list.push(&c.node);
    try std.testing.expectEqual(@as(?*Job, &b), solution.highestPriority(list));
}

test "highestPriority prefers the job closest to the front" {
    var list: solution.List = .{};
    var a: Job = .{ .name = "a", .priority = 3 };
    var b: Job = .{ .name = "b", .priority = 5 };
    var c: Job = .{ .name = "c", .priority = 5 };
    list.push(&a.node);
    list.push(&b.node);
    list.push(&c.node);
    try std.testing.expectEqual(@as(?*Job, &c), solution.highestPriority(list));
}

test "highestPriority of an empty list is null" {
    try std.testing.expectEqual(@as(?*Job, null), solution.highestPriority(.{}));
}

test "totalPriority sums priorities" {
    var list: solution.List = .{};
    var a: Job = .{ .name = "a", .priority = 255 };
    var b: Job = .{ .name = "b", .priority = 255 };
    var c: Job = .{ .name = "c", .priority = 3 };
    list.push(&a.node);
    list.push(&b.node);
    list.push(&c.node);
    try std.testing.expectEqual(@as(u32, 513), solution.totalPriority(list));
    try std.testing.expectEqual(@as(u32, 0), solution.totalPriority(.{}));
}

test "SumObserver sums notified values" {
    var sum = solution.SumObserver.init();
    sum.observer.notify(5);
    sum.observer.notify(-2);
    try std.testing.expectEqual(@as(i64, 3), sum.total);
}

test "MaxObserver keeps the largest value" {
    var max = solution.MaxObserver.init();
    try std.testing.expectEqual(@as(?i32, null), max.max);
    max.observer.notify(-7);
    try std.testing.expectEqual(@as(?i32, -7), max.max);
    max.observer.notify(4);
    max.observer.notify(-1);
    try std.testing.expectEqual(@as(?i32, 4), max.max);
}

test "broadcast notifies every observer" {
    var sum = solution.SumObserver.init();
    var max = solution.MaxObserver.init();
    const observers = [_]*solution.Observer{ &sum.observer, &max.observer };
    solution.broadcast(&observers, 5);
    solution.broadcast(&observers, -2);
    try std.testing.expectEqual(@as(i64, 3), sum.total);
    try std.testing.expectEqual(@as(?i32, 5), max.max);
}

test "broadcast without observers does nothing" {
    const sum = solution.SumObserver.init();
    solution.broadcast(&.{}, 9);
    try std.testing.expectEqual(@as(i64, 0), sum.total);
}
