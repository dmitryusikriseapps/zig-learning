const std = @import("std");
const solution = @import("solution.zig");

const io = std.testing.io;
const Io = std.Io;
const Duration = Io.Duration;

/// Generous slack for scheduling jitter on a busy machine.
const slack: Duration = .fromSeconds(2);

fn ms(n: i64) Duration {
    return .fromMilliseconds(n);
}

fn plus(a: Duration, b: Duration) Duration {
    return .fromNanoseconds(a.nanoseconds + b.nanoseconds);
}

fn since(start: Io.Timestamp) Duration {
    return start.untilNow(io, .awake);
}

fn expectAtLeast(min: Duration, actual: Duration) !void {
    if (actual.nanoseconds < min.nanoseconds) {
        std.debug.print("expected at least {f}, got {f}\n", .{ min, actual });
        return error.TestExpectedAtLeast;
    }
}

fn expectBelow(max: Duration, actual: Duration) !void {
    if (actual.nanoseconds >= max.nanoseconds) {
        std.debug.print("expected below {f}, got {f}\n", .{ max, actual });
        return error.TestExpectedBelow;
    }
}

fn setEach(events: []Io.Event, gap: Duration) Io.Cancelable!void {
    for (events) |*event| {
        try io.sleep(gap, .awake);
        event.set(io);
    }
}

test "waitAll returns at once when every event is set" {
    var events: [3]Io.Event = @splat(.unset);
    for (&events) |*event| event.set(io);
    try solution.waitAll(io, &events, .{ .duration = .{ .raw = .zero, .clock = .awake } });
    try solution.waitAll(io, &events, .none);
    try solution.waitAll(io, &.{}, .{ .duration = .{ .raw = .zero, .clock = .awake } });
}

test "waitAll waits for events set by another task" {
    var events: [4]Io.Event = @splat(.unset);
    var setter = try io.concurrent(setEach, .{ &events, ms(5) });
    defer setter.cancel(io) catch {};
    try solution.waitAll(io, &events, .{ .duration = .{ .raw = .fromSeconds(10), .clock = .awake } });
    for (&events) |*event| try std.testing.expect(event.isSet());

    var more: [2]Io.Event = @splat(.unset);
    var more_setter = try io.concurrent(setEach, .{ &more, ms(5) });
    defer more_setter.cancel(io) catch {};
    try solution.waitAll(io, &more, .none);
}

test "waitAll times out on an unset event" {
    var events: [3]Io.Event = @splat(.unset);
    events[0].set(io);
    events[2].set(io);
    const start = Io.Clock.awake.now(io);
    try std.testing.expectError(error.Timeout, solution.waitAll(io, &events, .{ .duration = .{ .raw = ms(30), .clock = .awake } }));
    try expectAtLeast(ms(30), since(start));
    try expectBelow(plus(ms(30), slack), since(start));
}

test "waitAll shares one deadline across all events" {
    // Each event is set 15ms after the previous one: every single wait is shorter than the
    // timeout, but all six together take at least 90ms.
    var events: [6]Io.Event = @splat(.unset);
    var setter = try io.concurrent(setEach, .{ &events, ms(15) });
    defer setter.cancel(io) catch {};
    const start = Io.Clock.awake.now(io);
    try std.testing.expectError(error.Timeout, solution.waitAll(io, &events, .{ .duration = .{ .raw = ms(50), .clock = .awake } }));
    try expectAtLeast(ms(50), since(start));
    try expectBelow(plus(ms(50), slack), since(start));
    try std.testing.expect(!events[5].isSet());
}

test "waitAll accepts a deadline" {
    var events: [2]Io.Event = @splat(.unset);
    const past: Io.Clock.Timestamp = .{ .raw = Io.Clock.awake.now(io), .clock = .awake };
    const start = Io.Clock.awake.now(io);
    try std.testing.expectError(error.Timeout, solution.waitAll(io, &events, .{ .deadline = past }));
    try expectBelow(slack, since(start));
    for (&events) |*event| event.set(io);
    try solution.waitAll(io, &events, .{ .deadline = past });
}

var canceled_work: std.atomic.Value(u32) = .init(0);

fn double(task_io: Io, input: u32) Io.Cancelable!u32 {
    _ = task_io;
    return input * 2;
}

fn slowDouble(task_io: Io, input: u32) Io.Cancelable!u32 {
    task_io.sleep(.fromMilliseconds(input), .awake) catch |err| {
        _ = canceled_work.fetchAdd(1, .monotonic);
        return err;
    };
    return input * 2;
}

test "withTimeout returns the result of fast work" {
    try std.testing.expectEqual(@as(u32, 42), try solution.withTimeout(io, double, 21, .fromSeconds(10)));
    canceled_work.store(0, .monotonic);
    try std.testing.expectEqual(@as(u32, 40), try solution.withTimeout(io, slowDouble, 20, .fromSeconds(10)));
    try std.testing.expectEqual(@as(u32, 0), canceled_work.load(.monotonic));
}

test "withTimeout cancels slow work" {
    canceled_work.store(0, .monotonic);
    const start = Io.Clock.awake.now(io);
    try std.testing.expectError(error.Timeout, solution.withTimeout(io, slowDouble, 3000, ms(30)));
    try expectAtLeast(ms(30), since(start));
    try expectBelow(ms(2500), since(start));
    try std.testing.expectEqual(@as(u32, 1), canceled_work.load(.monotonic));
}

test "withTimeout cancels the timer when the work wins" {
    // A timer left running for an hour would block until it fires.
    const start = Io.Clock.awake.now(io);
    for (0..5) |i| {
        try std.testing.expectEqual(@as(u32, @intCast(2 * i)), try solution.withTimeout(io, double, @intCast(i), .fromSeconds(3600)));
    }
    try expectBelow(slack, since(start));
}

test "withTimeout runs the work concurrently" {
    // Without async capacity, `io.async` would run the work to completion before the timer starts.
    var no_async: Io.Threaded = .init(std.testing.allocator, .{ .async_limit = .nothing });
    defer no_async.deinit();
    canceled_work.store(0, .monotonic);
    try std.testing.expectError(error.Timeout, solution.withTimeout(no_async.io(), slowDouble, 300, ms(20)));
    try std.testing.expectEqual(@as(u32, 1), canceled_work.load(.monotonic));
}

test "withTimeout needs concurrency" {
    var single: Io.Threaded = .init_single_threaded;
    try std.testing.expectError(error.ConcurrencyUnavailable, solution.withTimeout(single.io(), double, 1, ms(10)));

    canceled_work.store(0, .monotonic);
    var limited: Io.Threaded = .init(std.testing.allocator, .{ .concurrent_limit = .limited(1) });
    defer limited.deinit();
    const start = Io.Clock.awake.now(io);
    try std.testing.expectError(error.ConcurrencyUnavailable, solution.withTimeout(limited.io(), slowDouble, 3000, ms(10)));
    try expectBelow(ms(2500), since(start));
    try std.testing.expectEqual(@as(u32, 1), canceled_work.load(.monotonic));
}

test "Flaky fails until its failures are used up" {
    var flaky: solution.Flaky = .{ .failures_left = 2, .value = 7 };
    try std.testing.expectError(error.Unavailable, flaky.call());
    try std.testing.expectError(error.Unavailable, flaky.call());
    try std.testing.expectEqual(@as(u32, 7), try flaky.call());
    try std.testing.expectEqual(@as(u32, 7), try flaky.call());
    try std.testing.expectEqual(@as(u32, 4), flaky.calls);
    try std.testing.expectEqual(@as(u32, 0), flaky.failures_left);
}

test "retryUntil returns once the call succeeds" {
    var flaky: solution.Flaky = .{ .failures_left = 3, .value = 99 };
    const start = Io.Clock.awake.now(io);
    try std.testing.expectEqual(@as(u32, 99), try solution.retryUntil(io, &flaky, ms(5), .fromSeconds(10)));
    try std.testing.expectEqual(@as(u32, 4), flaky.calls);
    try expectAtLeast(ms(15), since(start));
    try expectBelow(plus(ms(15), slack), since(start));
}

test "retryUntil does not sleep after a first success" {
    var flaky: solution.Flaky = .{ .failures_left = 0, .value = 1 };
    const start = Io.Clock.awake.now(io);
    try std.testing.expectEqual(@as(u32, 1), try solution.retryUntil(io, &flaky, .fromSeconds(5), .fromSeconds(10)));
    try std.testing.expectEqual(@as(u32, 1), flaky.calls);
    try expectBelow(slack, since(start));
}

test "retryUntil gives up at the deadline" {
    var flaky: solution.Flaky = .{ .failures_left = std.math.maxInt(u32), .value = 0 };
    const start = Io.Clock.awake.now(io);
    try std.testing.expectError(error.Timeout, solution.retryUntil(io, &flaky, ms(20), ms(50)));
    try expectAtLeast(ms(50), since(start));
    try expectBelow(plus(ms(50), slack), since(start));
    try std.testing.expect(flaky.calls >= 2 and flaky.calls <= 4);
}

test "retryUntil never sleeps past the deadline" {
    var flaky: solution.Flaky = .{ .failures_left = std.math.maxInt(u32), .value = 0 };
    const start = Io.Clock.awake.now(io);
    try std.testing.expectError(error.Timeout, solution.retryUntil(io, &flaky, .fromSeconds(10), ms(40)));
    try expectAtLeast(ms(40), since(start));
    try expectBelow(plus(ms(40), slack), since(start));
    // One call at the start and one at the deadline.
    try std.testing.expectEqual(@as(u32, 2), flaky.calls);
}

test "retryUntil with no time left calls once" {
    var flaky: solution.Flaky = .{ .failures_left = 5, .value = 0 };
    try std.testing.expectError(error.Timeout, solution.retryUntil(io, &flaky, ms(10), .zero));
    try std.testing.expectEqual(@as(u32, 1), flaky.calls);
    var lucky: solution.Flaky = .{ .failures_left = 0, .value = 3 };
    try std.testing.expectEqual(@as(u32, 3), try solution.retryUntil(io, &lucky, ms(10), .zero));
}

test "retryUntil stops when canceled" {
    var flaky: solution.Flaky = .{ .failures_left = std.math.maxInt(u32), .value = 0 };
    var future = try io.concurrent(solution.retryUntil, .{ io, &flaky, ms(5), .fromSeconds(3600) });
    try io.sleep(ms(20), .awake);
    const start = Io.Clock.awake.now(io);
    try std.testing.expectError(error.Canceled, future.cancel(io));
    try expectBelow(slack, since(start));
    try std.testing.expect(flaky.calls >= 1);
}
