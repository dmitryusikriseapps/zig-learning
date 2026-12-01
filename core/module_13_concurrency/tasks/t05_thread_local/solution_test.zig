const std = @import("std");
const builtin = @import("builtin");
const solution = @import("solution.zig");

test "countCall counts calls on the current thread" {
    solution.resetCalls();
    try std.testing.expectEqual(@as(u32, 0), solution.callCount());
    try std.testing.expectEqual(@as(u32, 1), solution.countCall());
    try std.testing.expectEqual(@as(u32, 2), solution.countCall());
    try std.testing.expectEqual(@as(u32, 2), solution.callCount());
    solution.resetCalls();
    try std.testing.expectEqual(@as(u32, 0), solution.callCount());
}

fn countInThread(times: u32, out: *u32) void {
    for (0..times) |_| _ = solution.countCall();
    out.* = solution.callCount();
}

test "each thread starts with its own counter" {
    if (builtin.single_threaded) return error.SkipZigTest;
    solution.resetCalls();
    _ = solution.countCall();
    var first: u32 = 0;
    var second: u32 = 0;
    const a = try std.Thread.spawn(.{}, countInThread, .{ 3, &first });
    const b = try std.Thread.spawn(.{}, countInThread, .{ 5, &second });
    a.join();
    b.join();
    try std.testing.expectEqual(@as(u32, 3), first);
    try std.testing.expectEqual(@as(u32, 5), second);
    try std.testing.expectEqual(@as(u32, 1), solution.callCount());
}

test "countOnThreads reports every job's own count" {
    solution.resetCalls();
    _ = solution.countCall();
    _ = solution.countCall();
    const calls = [_]u32{ 4, 0, 1000, 7, 1, 250, 3, 9 };
    var results: [calls.len]u32 = @splat(99);
    try solution.countOnThreads(&calls, &results);
    try std.testing.expectEqualSlices(u32, &calls, &results);
    try std.testing.expectEqual(@as(u32, 2), solution.callCount());
}

test "countOnThreads accepts no jobs" {
    solution.resetCalls();
    try solution.countOnThreads(&.{}, &.{});
    try std.testing.expectEqual(@as(u32, 0), solution.callCount());
}

test "countOnThreads rejects too many jobs" {
    const calls: [9]u32 = @splat(1);
    var results: [9]u32 = @splat(0);
    try std.testing.expectError(error.TooManyJobs, solution.countOnThreads(&calls, &results));
    const untouched: [9]u32 = @splat(0);
    try std.testing.expectEqualSlices(u32, &untouched, &results);
}

test "formatScratch formats decimal numbers" {
    try std.testing.expectEqualStrings("0", solution.formatScratch(0));
    try std.testing.expectEqualStrings("42", solution.formatScratch(42));
    try std.testing.expectEqualStrings("18446744073709551615", solution.formatScratch(std.math.maxInt(u64)));
}

test "formatScratch reuses one buffer per thread" {
    const first = solution.formatScratch(123);
    const first_ptr = first.ptr;
    const second = solution.formatScratch(98765);
    try std.testing.expectEqual(first_ptr, second.ptr);
    try std.testing.expectEqualStrings("98765", second);
}

fn formatInThread(base: u64, failures: *u32, ptr: *usize) void {
    for (0..20_000) |i| {
        const value = base + i;
        var expected: [20]u8 = undefined;
        const text = solution.formatScratch(value);
        if (!std.mem.eql(u8, std.fmt.bufPrint(&expected, "{d}", .{value}) catch unreachable, text)) failures.* += 1;
    }
    ptr.* = @intFromPtr(solution.formatScratch(base).ptr);
}

test "threads never overwrite each other's scratch buffer" {
    if (builtin.single_threaded) return error.SkipZigTest;
    const mine = solution.formatScratch(555);
    var failures: [4]u32 = @splat(0);
    var ptrs: [4]usize = @splat(0);
    var threads: [4]std.Thread = undefined;
    for (&threads, 0..) |*thread, i| {
        thread.* = try std.Thread.spawn(.{}, formatInThread, .{ @as(u64, i) * 1_000_000_007, &failures[i], &ptrs[i] });
    }
    for (threads) |thread| thread.join();
    try std.testing.expectEqualSlices(u32, &.{ 0, 0, 0, 0 }, &failures);
    for (ptrs) |ptr| try std.testing.expect(ptr != @intFromPtr(mine.ptr));
    try std.testing.expectEqualStrings("555", mine);
}

test "workerCount depends on the build" {
    if (builtin.single_threaded) {
        try std.testing.expectEqual(@as(usize, 1), solution.workerCount(4));
    } else {
        try std.testing.expectEqual(@as(usize, 4), solution.workerCount(4));
    }
    try std.testing.expectEqual(@as(usize, 1), solution.workerCount(0));
    try std.testing.expectEqual(@as(usize, 1), solution.workerCount(1));
}
