const std = @import("std");
const solution = @import("solution.zig");

const io = std.testing.io;

test "waitForSignal returns the value once the signal is set" {
    var signal: std.Io.Event = .unset;
    var canceled: std.atomic.Value(u32) = .init(0);
    signal.set(io);
    try std.testing.expectEqual(@as(u32, 5), try solution.waitForSignal(io, &signal, 5, &canceled));
    try std.testing.expectEqual(@as(u32, 0), canceled.load(.monotonic));
}

test "waitForSignal wakes up when another task sets the signal" {
    var signal: std.Io.Event = .unset;
    var canceled: std.atomic.Value(u32) = .init(0);
    var future = try io.concurrent(solution.waitForSignal, .{ io, &signal, 9, &canceled });
    signal.set(io);
    try std.testing.expectEqual(@as(u32, 9), try future.await(io));
    try std.testing.expectEqual(@as(u32, 0), canceled.load(.monotonic));
}

test "cancelWaiter cancels the waiting task" {
    for (0..20) |_| {
        const report = try solution.cancelWaiter(io);
        try std.testing.expectError(error.Canceled, report.result);
        try std.testing.expectEqual(@as(u32, 1), report.cleanups);
    }
}

test "finish sets done" {
    var done: std.Io.Event = .unset;
    try std.testing.expectEqual(@as(u32, 3), try solution.finish(io, &done, 3));
    try std.testing.expect(done.isSet());
}

test "canceling a finished task returns its result" {
    for (0..20) |i| {
        try std.testing.expectEqual(@as(u32, @intCast(i)), try solution.cancelFinished(io, @intCast(i)));
    }
}

test "crunch completes without cancelation" {
    var progress: std.atomic.Value(u64) = .init(0);
    try std.testing.expectEqual(@as(u64, 49_995_000), try solution.crunch(io, 10_000, &progress));
    try std.testing.expectEqual(@as(u64, 10_000), progress.load(.monotonic));
    try std.testing.expectEqual(@as(u64, 0), try solution.crunch(io, 0, &progress));
}

test "crunch stops when canceled" {
    var progress: std.atomic.Value(u64) = .init(0);
    var future = try io.concurrent(solution.crunch, .{ io, std.math.maxInt(u64), &progress });
    while (progress.load(.monotonic) == 0) std.atomic.spinLoopHint();
    try std.testing.expectError(error.Canceled, future.cancel(io));
    const stopped_at = progress.load(.monotonic);
    try std.testing.expect(stopped_at > 0 and stopped_at < std.math.maxInt(u64));
}

test "cancelGroup cancels every worker" {
    for ([_]u32{ 0, 1, 5, 12 }) |worker_count| {
        try std.testing.expectEqual(worker_count, try solution.cancelGroup(io, worker_count));
    }
}

test "cancelation helpers need concurrency" {
    var single: std.Io.Threaded = .init_single_threaded;
    try std.testing.expectError(error.ConcurrencyUnavailable, solution.cancelWaiter(single.io()));
    try std.testing.expectError(error.ConcurrencyUnavailable, solution.cancelFinished(single.io(), 1));
    try std.testing.expectError(error.ConcurrencyUnavailable, solution.cancelGroup(single.io(), 1));
}

test "cancelGroup cancels started workers when a start fails" {
    var limited: std.Io.Threaded = .init(std.testing.allocator, .{ .concurrent_limit = .limited(2) });
    defer limited.deinit();
    try std.testing.expectError(error.ConcurrencyUnavailable, solution.cancelGroup(limited.io(), 3));
}
