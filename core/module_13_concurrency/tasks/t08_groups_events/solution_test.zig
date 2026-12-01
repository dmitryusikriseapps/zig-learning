const std = @import("std");
const solution = @import("solution.zig");

const io = std.testing.io;
const gpa = std.testing.allocator;

test "parseJob stores a value or an error" {
    var ok: solution.Job = .{ .text = "1234" };
    solution.parseJob(&ok);
    try std.testing.expectEqual(@as(?u32, 1234), ok.value);
    try std.testing.expectEqual(@as(?std.fmt.ParseIntError, null), ok.err);

    var bad: solution.Job = .{ .text = "12x" };
    solution.parseJob(&bad);
    try std.testing.expectEqual(@as(?u32, null), bad.value);
    try std.testing.expectEqual(@as(?std.fmt.ParseIntError, error.InvalidCharacter), bad.err);

    var big: solution.Job = .{ .text = "4294967296" };
    solution.parseJob(&big);
    try std.testing.expectEqual(@as(?std.fmt.ParseIntError, error.Overflow), big.err);
}

test "parseAll sums every job" {
    var jobs = [_]solution.Job{ .{ .text = "1" }, .{ .text = "20" }, .{ .text = "300" }, .{ .text = "4294967295" } };
    try std.testing.expectEqual(@as(u64, 4294967616), try solution.parseAll(io, &jobs));
    for (jobs) |job| try std.testing.expect(job.value != null);
    try std.testing.expectEqual(@as(u64, 0), try solution.parseAll(io, &.{}));
}

test "parseAll handles many jobs" {
    const jobs = try gpa.alloc(solution.Job, 200);
    defer gpa.free(jobs);
    var texts: [200][8]u8 = undefined;
    for (jobs, &texts, 0..) |*job, *text, i| job.* = .{ .text = try std.fmt.bufPrint(text, "{d}", .{i * 3}) };
    try std.testing.expectEqual(@as(u64, 59_700), try solution.parseAll(io, jobs));
}

test "parseAll returns the error of the first failed job" {
    var jobs = [_]solution.Job{ .{ .text = "7" }, .{ .text = "99999999999" }, .{ .text = "8" }, .{ .text = "" } };
    try std.testing.expectError(error.Overflow, solution.parseAll(io, &jobs));
    try std.testing.expectEqual(@as(?u32, 8), jobs[2].value);
    try std.testing.expectEqual(@as(?std.fmt.ParseIntError, error.InvalidCharacter), jobs[3].err);

    var later = [_]solution.Job{ .{ .text = "1a" }, .{ .text = "99999999999" } };
    try std.testing.expectError(error.InvalidCharacter, solution.parseAll(io, &later));
}

test "parseAll works without concurrency" {
    var single: std.Io.Threaded = .init_single_threaded;
    var jobs = [_]solution.Job{ .{ .text = "5" }, .{ .text = "6" } };
    try std.testing.expectEqual(@as(u64, 11), try solution.parseAll(single.io(), &jobs));
}

test "openGate holds every worker until the gate opens" {
    for ([_]u32{ 0, 1, 4, 16 }) |worker_count| {
        const result = try solution.openGate(io, worker_count);
        try std.testing.expectEqual(@as(u32, 0), result.before);
        try std.testing.expectEqual(worker_count, result.after);
    }
}

test "openGate fails without concurrency" {
    var single: std.Io.Threaded = .init_single_threaded;
    try std.testing.expectError(error.ConcurrencyUnavailable, solution.openGate(single.io(), 1));
}

test "openGate cancels started workers when a start fails" {
    var too_small: std.Io.Threaded = .init(gpa, .{ .concurrent_limit = .limited(2) });
    defer too_small.deinit();
    try std.testing.expectError(error.ConcurrencyUnavailable, solution.openGate(too_small.io(), 3));

    var just_enough: std.Io.Threaded = .init(gpa, .{ .concurrent_limit = .limited(2) });
    defer just_enough.deinit();
    const result = try solution.openGate(just_enough.io(), 2);
    try std.testing.expectEqual(@as(u32, 0), result.before);
    try std.testing.expectEqual(@as(u32, 2), result.after);
}
