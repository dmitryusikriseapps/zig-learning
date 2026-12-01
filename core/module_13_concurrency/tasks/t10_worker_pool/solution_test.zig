const std = @import("std");
const solution = @import("solution.zig");

const io = std.testing.io;
const gpa = std.testing.allocator;

const Inputs = struct {
    texts: [][]u8,

    /// Returns "0", "1", ... with the inputs at `invalid` replaced by "x<index>".
    fn init(count: usize, invalid: []const usize) !Inputs {
        const texts = try gpa.alloc([]u8, count);
        var filled: usize = 0;
        errdefer {
            for (texts[0..filled]) |text| gpa.free(text);
            gpa.free(texts);
        }
        for (texts, 0..) |*text, i| {
            const bad = std.mem.indexOfScalar(usize, invalid, i) != null;
            text.* = if (bad) try std.fmt.allocPrint(gpa, "x{d}", .{i}) else try std.fmt.allocPrint(gpa, "{d}", .{i});
            filled += 1;
        }
        return .{ .texts = texts };
    }

    fn deinit(self: Inputs) void {
        for (self.texts) |text| gpa.free(text);
        gpa.free(self.texts);
    }

    fn slice(self: Inputs) []const []const u8 {
        return @ptrCast(self.texts);
    }
};

fn expectReport(expected: solution.Report, got: solution.Report) !void {
    try std.testing.expectEqual(expected.processed, got.processed);
    try std.testing.expectEqual(expected.failed, got.failed);
    try std.testing.expectEqual(expected.sum, got.sum);
}

test "run processes every input" {
    const inputs: Inputs = try .init(1000, &.{});
    defer inputs.deinit();
    for ([_]usize{ 1, 3, 8 }) |worker_count| {
        for ([_]usize{ 1, 4, 64 }) |queue_capacity| {
            const report = try solution.run(io, gpa, inputs.slice(), .{
                .worker_count = worker_count,
                .queue_capacity = queue_capacity,
                .max_failures = 1,
            });
            try expectReport(.{ .processed = 1000, .failed = 0, .sum = 499_500 }, report);
        }
    }
}

test "run counts failures below the limit" {
    const inputs: Inputs = try .init(500, &.{ 0, 17, 499 });
    defer inputs.deinit();
    const report = try solution.run(io, gpa, inputs.slice(), .{ .worker_count = 4, .queue_capacity = 2, .max_failures = 4 });
    try expectReport(.{ .processed = 497, .failed = 3, .sum = 124_234 }, report);
}

test "run accepts large values and no inputs" {
    const report = try solution.run(io, gpa, &.{ "4294967295", "4294967295", "07" }, .{ .worker_count = 2, .queue_capacity = 1, .max_failures = 1 });
    try expectReport(.{ .processed = 3, .failed = 0, .sum = 8_589_934_597 }, report);
    const empty = try solution.run(io, gpa, &.{}, .{ .worker_count = 3, .queue_capacity = 1, .max_failures = 1 });
    try expectReport(.{ .processed = 0, .failed = 0, .sum = 0 }, empty);
}

test "run stops after too many failures" {
    const early: Inputs = try .init(50_000, &.{ 0, 1, 2 });
    defer early.deinit();
    for (0..10) |_| {
        try std.testing.expectError(error.TooManyFailures, solution.run(io, gpa, early.slice(), .{
            .worker_count = 4,
            .queue_capacity = 8,
            .max_failures = 3,
        }));
    }
    const late: Inputs = try .init(300, &.{ 100, 299 });
    defer late.deinit();
    try std.testing.expectError(error.TooManyFailures, solution.run(io, gpa, late.slice(), .{
        .worker_count = 2,
        .queue_capacity = 4,
        .max_failures = 2,
    }));
}

test "run rejects zero options" {
    const inputs = [_][]const u8{"1"};
    try std.testing.expectError(error.InvalidOptions, solution.run(io, gpa, &inputs, .{ .worker_count = 0, .queue_capacity = 1, .max_failures = 1 }));
    try std.testing.expectError(error.InvalidOptions, solution.run(io, gpa, &inputs, .{ .worker_count = 1, .queue_capacity = 0, .max_failures = 1 }));
    try std.testing.expectError(error.InvalidOptions, solution.run(io, gpa, &inputs, .{ .worker_count = 1, .queue_capacity = 1, .max_failures = 0 }));
}

test "run reports allocation failure" {
    const inputs = [_][]const u8{ "1", "2" };
    try std.testing.expectError(error.OutOfMemory, solution.run(io, std.testing.failing_allocator, &inputs, .{
        .worker_count = 1,
        .queue_capacity = 1,
        .max_failures = 1,
    }));
}

test "run fails cleanly without enough concurrency" {
    const inputs: Inputs = try .init(100, &.{});
    defer inputs.deinit();
    var single: std.Io.Threaded = .init_single_threaded;
    try std.testing.expectError(error.ConcurrencyUnavailable, solution.run(single.io(), gpa, inputs.slice(), .{
        .worker_count = 1,
        .queue_capacity = 1,
        .max_failures = 1,
    }));

    var limited: std.Io.Threaded = .init(gpa, .{ .concurrent_limit = .limited(2) });
    defer limited.deinit();
    try std.testing.expectError(error.ConcurrencyUnavailable, solution.run(limited.io(), gpa, inputs.slice(), .{
        .worker_count = 3,
        .queue_capacity = 1,
        .max_failures = 1,
    }));
}
