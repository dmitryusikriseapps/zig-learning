const std = @import("std");
const solution = @import("solution.zig");

const gpa = std.testing.allocator;
const Job = solution.Job;

fn job(priority: u8, seq: u64) Job {
    return .{ .name = "job", .priority = priority, .seq = seq };
}

test "compareJobs puts the higher priority first" {
    try std.testing.expectEqual(std.math.Order.lt, solution.compareJobs({}, job(9, 5), job(1, 0)));
    try std.testing.expectEqual(std.math.Order.gt, solution.compareJobs({}, job(1, 0), job(9, 5)));
}

test "compareJobs puts the earlier submission first on equal priority" {
    try std.testing.expectEqual(std.math.Order.lt, solution.compareJobs({}, job(4, 1), job(4, 2)));
    try std.testing.expectEqual(std.math.Order.gt, solution.compareJobs({}, job(4, 2), job(4, 1)));
    try std.testing.expectEqual(std.math.Order.eq, solution.compareJobs({}, job(4, 3), job(4, 3)));
}

fn expectRunOrder(scheduler: *solution.Scheduler, expected: []const []const u8) !void {
    for (expected) |name| {
        try std.testing.expectEqualStrings(name, scheduler.peek().?);
        try std.testing.expectEqualStrings(name, scheduler.next().?);
    }
    try std.testing.expectEqual(@as(?[]const u8, null), scheduler.next());
    try std.testing.expectEqual(@as(?[]const u8, null), scheduler.peek());
}

test "Scheduler runs jobs by priority" {
    var scheduler: solution.Scheduler = .{};
    defer scheduler.deinit(gpa);
    try scheduler.submit(gpa, "backup", 1);
    try scheduler.submit(gpa, "deploy", 9);
    try scheduler.submit(gpa, "email", 5);
    try std.testing.expectEqual(@as(usize, 3), scheduler.count());
    try expectRunOrder(&scheduler, &.{ "deploy", "email", "backup" });
    try std.testing.expectEqual(@as(usize, 0), scheduler.count());
}

test "Scheduler is first-in first-out among equal priorities" {
    var scheduler: solution.Scheduler = .{};
    defer scheduler.deinit(gpa);
    const names = [_][]const u8{ "a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p" };
    for (names, 0..) |name, i| try scheduler.submit(gpa, name, @intCast(i % 2));
    try expectRunOrder(&scheduler, &.{ "b", "d", "f", "h", "j", "l", "n", "p", "a", "c", "e", "g", "i", "k", "m", "o" });
}

test "Scheduler keeps first-in first-out order across interleaved runs" {
    var scheduler: solution.Scheduler = .{};
    defer scheduler.deinit(gpa);
    try scheduler.submit(gpa, "one", 3);
    try scheduler.submit(gpa, "two", 3);
    try std.testing.expectEqualStrings("one", scheduler.next().?);
    try scheduler.submit(gpa, "three", 3);
    try scheduler.submit(gpa, "urgent", 7);
    try scheduler.submit(gpa, "four", 3);
    try expectRunOrder(&scheduler, &.{ "urgent", "two", "three", "four" });
}

test "Scheduler with no jobs" {
    var scheduler: solution.Scheduler = .{};
    defer scheduler.deinit(gpa);
    try std.testing.expectEqual(@as(usize, 0), scheduler.count());
    try std.testing.expectEqual(@as(?[]const u8, null), scheduler.peek());
    try std.testing.expectEqual(@as(?[]const u8, null), scheduler.next());
}

test "Scheduler.submit leaves the scheduler unchanged on failure" {
    var failing = std.testing.FailingAllocator.init(gpa, .{ .fail_index = 0 });
    const allocator = failing.allocator();
    var scheduler: solution.Scheduler = .{};
    defer scheduler.deinit(allocator);
    try std.testing.expectError(error.OutOfMemory, scheduler.submit(allocator, "lost", 1));
    try std.testing.expectEqual(@as(usize, 0), scheduler.count());
    try std.testing.expectEqual(@as(?[]const u8, null), scheduler.peek());
}

test "topK returns the largest values, largest first" {
    const values = [_]i64{ 5, -2, 17, 8, 17, 0, 3, 11 };
    const top = try solution.topK(gpa, &values, 3);
    defer gpa.free(top);
    try std.testing.expectEqualSlices(i64, &.{ 17, 17, 11 }, top);
}

test "topK with k at least the length returns every value" {
    const values = [_]i64{ 4, -1, 9 };
    const top = try solution.topK(gpa, &values, 5);
    defer gpa.free(top);
    try std.testing.expectEqualSlices(i64, &.{ 9, 4, -1 }, top);
}

test "topK with k zero or no values is empty" {
    const none = try solution.topK(gpa, &.{ 1, 2, 3 }, 0);
    defer gpa.free(none);
    try std.testing.expectEqual(@as(usize, 0), none.len);
    const empty = try solution.topK(gpa, &.{}, 4);
    defer gpa.free(empty);
    try std.testing.expectEqual(@as(usize, 0), empty.len);
}

test "topK keeps only k values in memory" {
    var values: [1000]i64 = undefined;
    for (&values, 0..) |*value, i| value.* = @intCast((i * 7919) % 1000);
    var buffer: [1024]u8 = undefined;
    var fba = std.heap.FixedBufferAllocator.init(&buffer);
    const top = try solution.topK(fba.allocator(), &values, 3);
    try std.testing.expectEqualSlices(i64, &.{ 999, 998, 997 }, top);
}

test "topK reports allocation failure without leaking" {
    var fail_index: usize = 0;
    while (fail_index < 2) : (fail_index += 1) {
        var failing = std.testing.FailingAllocator.init(gpa, .{ .fail_index = fail_index });
        try std.testing.expectError(error.OutOfMemory, solution.topK(failing.allocator(), &.{ 3, 1, 2 }, 2));
        try std.testing.expectEqual(failing.allocated_bytes, failing.freed_bytes);
    }
}

test "nearest returns the closest values, closest first" {
    const values = [_]i32{ 1, 15, 9, 12, 4, 30 };
    const result = try solution.nearest(gpa, &values, 10, 3);
    defer gpa.free(result);
    try std.testing.expectEqualSlices(i32, &.{ 9, 12, 15 }, result);
}

test "nearest puts the smaller value first on equal distance" {
    const values = [_]i32{ 13, 7, 10, 7, 13 };
    const result = try solution.nearest(gpa, &values, 10, 5);
    defer gpa.free(result);
    try std.testing.expectEqualSlices(i32, &.{ 10, 7, 7, 13, 13 }, result);
}

test "nearest depends on the target" {
    const values = [_]i32{ -20, -5, 0, 5, 20 };
    const low = try solution.nearest(gpa, &values, -8, 2);
    defer gpa.free(low);
    try std.testing.expectEqualSlices(i32, &.{ -5, 0 }, low);
    const high = try solution.nearest(gpa, &values, 14, 2);
    defer gpa.free(high);
    try std.testing.expectEqualSlices(i32, &.{ 20, 5 }, high);
}

test "nearest with k above the length returns every value" {
    const result = try solution.nearest(gpa, &.{ 3, 1 }, 0, 10);
    defer gpa.free(result);
    try std.testing.expectEqualSlices(i32, &.{ 1, 3 }, result);
}

test "nearest handles extreme values without overflow" {
    const max = std.math.maxInt(i32);
    const min = std.math.minInt(i32);
    const result = try solution.nearest(gpa, &.{ max, min, 0 }, min, 3);
    defer gpa.free(result);
    try std.testing.expectEqualSlices(i32, &.{ min, 0, max }, result);
}

test "nearest reports allocation failure without leaking" {
    var fail_index: usize = 0;
    while (fail_index < 2) : (fail_index += 1) {
        var failing = std.testing.FailingAllocator.init(gpa, .{ .fail_index = fail_index });
        try std.testing.expectError(error.OutOfMemory, solution.nearest(failing.allocator(), &.{ 3, 1, 2 }, 0, 2));
        try std.testing.expectEqual(failing.allocated_bytes, failing.freed_bytes);
    }
}

test "mergeSorted merges sorted slices" {
    const lists = [_][]const i32{
        &.{ 1, 4, 9 },
        &.{ 2, 3, 10, 11 },
        &.{},
        &.{ -5, 4, 12 },
    };
    const merged = try solution.mergeSorted(gpa, &lists);
    defer gpa.free(merged);
    try std.testing.expectEqualSlices(i32, &.{ -5, 1, 2, 3, 4, 4, 9, 10, 11, 12 }, merged);
}

test "mergeSorted of one slice copies it" {
    const source = [_]i32{ 1, 1, 2 };
    const merged = try solution.mergeSorted(gpa, &.{&source});
    defer gpa.free(merged);
    try std.testing.expectEqualSlices(i32, &source, merged);
    try std.testing.expect(merged.ptr != &source);
}

test "mergeSorted of no values is empty" {
    const none = try solution.mergeSorted(gpa, &.{});
    defer gpa.free(none);
    try std.testing.expectEqual(@as(usize, 0), none.len);
    const empty = try solution.mergeSorted(gpa, &.{ &.{}, &.{} });
    defer gpa.free(empty);
    try std.testing.expectEqual(@as(usize, 0), empty.len);
}

test "mergeSorted merges many slices" {
    var storage: [20][10]i32 = undefined;
    var lists: [20][]const i32 = undefined;
    for (&storage, &lists, 0..) |*row, *list, r| {
        for (row, 0..) |*value, c| value.* = @intCast(c * 20 + r);
        list.* = row;
    }
    const merged = try solution.mergeSorted(gpa, &lists);
    defer gpa.free(merged);
    try std.testing.expectEqual(@as(usize, 200), merged.len);
    for (merged, 0..) |value, i| try std.testing.expectEqual(@as(i32, @intCast(i)), value);
}

fn mergeScenario(allocator: std.mem.Allocator) !void {
    const lists = [_][]const i32{ &.{ 1, 5 }, &.{ 2, 6 }, &.{ 3, 7 }, &.{ 4, 8 } };
    const merged = try solution.mergeSorted(allocator, &lists);
    defer allocator.free(merged);
    try std.testing.expectEqualSlices(i32, &.{ 1, 2, 3, 4, 5, 6, 7, 8 }, merged);
}

test "mergeSorted leaks nothing under every allocation failure" {
    try std.testing.checkAllAllocationFailures(gpa, mergeScenario, .{});
}
