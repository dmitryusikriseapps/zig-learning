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

fn ns(n: i96) Duration {
    return .fromNanoseconds(n);
}

fn at(n: i96) Io.Timestamp {
    return .fromNanoseconds(n);
}

fn since(start: Io.Timestamp) Duration {
    return start.untilNow(io, .awake);
}

test "Backoff without jitter doubles up to the cap" {
    var prng: std.Random.DefaultPrng = .init(1);
    const r = prng.random();
    const backoff: solution.Backoff = .{ .base = ms(10), .cap = ms(300), .jitter = .none };
    const expected = [_]i64{ 10, 20, 40, 80, 160, 300, 300, 300 };
    for (expected, 0..) |value, attempt| {
        try std.testing.expectEqual(ms(value), backoff.delay(r, @intCast(attempt)));
    }
}

test "Backoff saturates on huge attempts" {
    var prng: std.Random.DefaultPrng = .init(2);
    const r = prng.random();
    const backoff: solution.Backoff = .{ .base = ns(3), .cap = .fromSeconds(60), .jitter = .none };
    for ([_]u32{ 35, 40, 62, 63, 64, 65, 100, 1000, std.math.maxInt(u32) }) |attempt| {
        try std.testing.expectEqual(Duration.fromSeconds(60), backoff.delay(r, attempt));
    }
    try std.testing.expectEqual(ns(3 << 34), backoff.delay(r, 34));
    const max_cap: solution.Backoff = .{ .base = ns(1), .cap = ns(std.math.maxInt(i64)), .jitter = .none };
    try std.testing.expectEqual(ns(1 << 62), max_cap.delay(r, 62));
    try std.testing.expectEqual(ns(std.math.maxInt(i64)), max_cap.delay(r, 63));
    try std.testing.expectEqual(ns(std.math.maxInt(i64)), max_cap.delay(r, std.math.maxInt(u32)));
    const big_base: solution.Backoff = .{ .base = ns(1 << 40), .cap = .fromSeconds(2000), .jitter = .none };
    for ([_]u32{ 11, 23, 24, 30, 63 }) |attempt| try std.testing.expectEqual(Duration.fromSeconds(2000), big_base.delay(r, attempt));
    const zero: solution.Backoff = .{ .base = .zero, .cap = ms(5), .jitter = .none };
    try std.testing.expectEqual(Duration.zero, zero.delay(r, std.math.maxInt(u32)));
    const equal_base: solution.Backoff = .{ .base = ms(5), .cap = ms(5), .jitter = .none };
    try std.testing.expectEqual(ms(5), equal_base.delay(r, 0));
}

test "Backoff with full jitter spreads over the whole range" {
    var prng: std.Random.DefaultPrng = .init(3);
    const r = prng.random();
    const backoff: solution.Backoff = .{ .base = ns(1000), .cap = ns(1_000_000) };
    try std.testing.expectEqual(solution.Jitter.full, backoff.jitter);
    var low = false;
    var high = false;
    var sum: i96 = 0;
    for (0..10_000) |_| {
        const d = backoff.delay(r, 3).nanoseconds;
        try std.testing.expect(d >= 0 and d <= 8000);
        low = low or d < 1000;
        high = high or d > 7000;
        sum += d;
    }
    try std.testing.expect(low and high);
    try std.testing.expect(@divTrunc(sum, 10_000) > 3800 and @divTrunc(sum, 10_000) < 4200);
    for (0..1000) |_| {
        const d = backoff.delay(r, 50).nanoseconds;
        try std.testing.expect(d >= 0 and d <= 1_000_000);
    }
}

test "Backoff with equal jitter keeps at least half" {
    var prng: std.Random.DefaultPrng = .init(4);
    const r = prng.random();
    const backoff: solution.Backoff = .{ .base = ns(1000), .cap = ns(1_000_000), .jitter = .equal };
    var low = false;
    var high = false;
    for (0..10_000) |_| {
        const d = backoff.delay(r, 2).nanoseconds;
        try std.testing.expect(d >= 2000 and d <= 4000);
        low = low or d < 2200;
        high = high or d > 3800;
    }
    try std.testing.expect(low and high);
    const odd: solution.Backoff = .{ .base = ns(3), .cap = ns(3), .jitter = .equal };
    var saw: [4]bool = @splat(false);
    for (0..1000) |_| {
        const d = odd.delay(r, 0).nanoseconds;
        try std.testing.expect(d >= 1 and d <= 3);
        saw[@intCast(d)] = true;
    }
    try std.testing.expect(saw[1] and saw[2] and saw[3]);
}

test "Flaky fails until its failures are used up" {
    var flaky: solution.Flaky = .{ .failures_left = 1, .value = 5 };
    try std.testing.expectError(error.Unavailable, flaky.call());
    try std.testing.expectEqual(@as(u32, 5), try flaky.call());
    try std.testing.expectEqual(@as(u32, 2), flaky.calls);
}

test "retry sleeps the backoff delays between calls" {
    var prng: std.Random.DefaultPrng = .init(5);
    var flaky: solution.Flaky = .{ .failures_left = 3, .value = 77 };
    var delays: [5]Duration = @splat(ms(-1));
    const backoff: solution.Backoff = .{ .base = ms(4), .cap = ms(100), .jitter = .none };
    const start = Io.Clock.awake.now(io);
    try std.testing.expectEqual(@as(u32, 77), try solution.retry(io, prng.random(), backoff, &flaky, &delays));
    try std.testing.expectEqual(@as(u32, 4), flaky.calls);
    try std.testing.expectEqualSlices(Duration, &.{ ms(4), ms(8), ms(16), ms(-1), ms(-1) }, &delays);
    try std.testing.expect(since(start).nanoseconds >= ms(28).nanoseconds);
    try std.testing.expect(since(start).nanoseconds < ms(28).nanoseconds + slack.nanoseconds);
}

test "retry records jittered delays from the given generator" {
    var prng: std.Random.DefaultPrng = .init(6);
    var flaky: solution.Flaky = .{ .failures_left = 4, .value = 1 };
    var delays: [4]Duration = undefined;
    const backoff: solution.Backoff = .{ .base = ms(2), .cap = ms(10), .jitter = .full };
    try std.testing.expectEqual(@as(u32, 1), try solution.retry(io, prng.random(), backoff, &flaky, &delays));
    var again: std.Random.DefaultPrng = .init(6);
    for (delays, 0..) |d, attempt| try std.testing.expectEqual(backoff.delay(again.random(), @intCast(attempt)), d);
}

test "retry gives up after the last attempt" {
    var prng: std.Random.DefaultPrng = .init(7);
    var flaky: solution.Flaky = .{ .failures_left = 10, .value = 1 };
    var delays: [3]Duration = undefined;
    const backoff: solution.Backoff = .{ .base = ms(1), .cap = ms(2), .jitter = .none };
    try std.testing.expectError(error.Unavailable, solution.retry(io, prng.random(), backoff, &flaky, &delays));
    try std.testing.expectEqual(@as(u32, 4), flaky.calls);
    try std.testing.expectEqualSlices(Duration, &.{ ms(1), ms(2), ms(2) }, &delays);

    var once: solution.Flaky = .{ .failures_left = 1, .value = 1 };
    const start = Io.Clock.awake.now(io);
    try std.testing.expectError(error.Unavailable, solution.retry(io, prng.random(), .{ .base = .fromSeconds(60), .cap = .fromSeconds(60) }, &once, &.{}));
    try std.testing.expectEqual(@as(u32, 1), once.calls);
    try std.testing.expect(since(start).nanoseconds < slack.nanoseconds);
}

test "retry stops when canceled" {
    var prng: std.Random.DefaultPrng = .init(8);
    var flaky: solution.Flaky = .{ .failures_left = 10, .value = 1 };
    var delays: [5]Duration = undefined;
    const backoff: solution.Backoff = .{ .base = .fromSeconds(3600), .cap = .fromSeconds(3600), .jitter = .none };
    var future = try io.concurrent(solution.retry, .{ io, prng.random(), backoff, &flaky, &delays });
    try io.sleep(ms(10), .awake);
    try std.testing.expectError(error.Canceled, future.cancel(io));
    try std.testing.expectEqual(@as(u32, 1), flaky.calls);
}

test "Reservoir keeps the first items while it has room" {
    var prng: std.Random.DefaultPrng = .init(9);
    var slots: [4]u32 = undefined;
    var reservoir: solution.Reservoir = .init(&slots);
    try std.testing.expectEqual(@as(u64, 0), reservoir.seen);
    try std.testing.expectEqual(@as(usize, 0), reservoir.sample().len);
    for ([_]u32{ 10, 20, 30 }) |item| reservoir.add(prng.random(), item);
    try std.testing.expectEqualSlices(u32, &.{ 10, 20, 30 }, reservoir.sample());
    reservoir.add(prng.random(), 40);
    try std.testing.expectEqualSlices(u32, &.{ 10, 20, 30, 40 }, reservoir.sample());
    try std.testing.expectEqual(@as(u64, 4), reservoir.seen);
}

test "Reservoir replaces items with Algorithm R" {
    var prng: std.Random.DefaultPrng = .init(10);
    var slots: [3]u32 = undefined;
    var reservoir: solution.Reservoir = .init(&slots);
    var expected: [3]u32 = undefined;
    var check: std.Random.DefaultPrng = .init(10);
    for (0..100) |i| {
        const item: u32 = @intCast(i);
        reservoir.add(prng.random(), item);
        if (i < 3) {
            expected[i] = item;
        } else {
            const j = check.random().uintLessThan(u64, i + 1);
            if (j < 3) expected[@intCast(j)] = item;
        }
    }
    try std.testing.expectEqualSlices(u32, &expected, reservoir.sample());
    try std.testing.expectEqual(@as(u64, 100), reservoir.seen);
}

test "Reservoir samples uniformly" {
    var prng: std.Random.DefaultPrng = .init(11);
    var counts: [10]u32 = @splat(0);
    for (0..20_000) |_| {
        var slots: [2]u32 = undefined;
        var reservoir: solution.Reservoir = .init(&slots);
        for (0..10) |i| reservoir.add(prng.random(), @intCast(i));
        for (reservoir.sample()) |item| counts[item] += 1;
    }
    // Each item is kept with probability 2/10.
    for (counts) |count| try std.testing.expect(count > 3_600 and count < 4_400);
}

test "Reservoir with no slots keeps nothing" {
    var prng: std.Random.DefaultPrng = .init(12);
    var reservoir: solution.Reservoir = .init(&.{});
    for (0..10) |i| reservoir.add(prng.random(), @intCast(i));
    try std.testing.expectEqual(@as(usize, 0), reservoir.sample().len);
    try std.testing.expectEqual(@as(u64, 10), reservoir.seen);
}

test "TokenBucket starts full" {
    var bucket: solution.TokenBucket = .init(3, ms(100), at(5));
    try std.testing.expectEqual(@as(u32, 3), bucket.tokens);
    try std.testing.expectEqual(at(5), bucket.last);
    try std.testing.expect(bucket.tryTake(at(5), 2));
    try std.testing.expect(bucket.tryTake(at(5), 1));
    try std.testing.expect(!bucket.tryTake(at(5), 1));
    try std.testing.expect(bucket.tryTake(at(5), 0));
    try std.testing.expectEqual(@as(u32, 0), bucket.tokens);
}

test "TokenBucket earns one token per interval" {
    var bucket: solution.TokenBucket = .init(5, ns(100), at(0));
    try std.testing.expect(bucket.tryTake(at(0), 5));
    try std.testing.expect(!bucket.tryTake(at(99), 1));
    try std.testing.expect(bucket.tryTake(at(100), 1));
    try std.testing.expect(!bucket.tryTake(at(150), 1));
    // Time between token boundaries is kept for the next token.
    try std.testing.expect(bucket.tryTake(at(200), 1));
    bucket.refill(at(450));
    try std.testing.expectEqual(@as(u32, 2), bucket.tokens);
    try std.testing.expectEqual(at(400), bucket.last);
    bucket.refill(at(499));
    try std.testing.expectEqual(@as(u32, 2), bucket.tokens);
    bucket.refill(at(500));
    try std.testing.expectEqual(@as(u32, 3), bucket.tokens);
}

test "TokenBucket never holds more than its capacity" {
    var bucket: solution.TokenBucket = .init(2, ns(10), at(0));
    try std.testing.expect(bucket.tryTake(at(0), 1));
    bucket.refill(at(1_000_005));
    try std.testing.expectEqual(@as(u32, 2), bucket.tokens);
    try std.testing.expectEqual(at(1_000_005), bucket.last);
    try std.testing.expect(!bucket.tryTake(at(1_000_005), 3));
    try std.testing.expect(bucket.tryTake(at(1_000_005), 2));
    // A full bucket earns nothing while it stays full.
    try std.testing.expect(!bucket.tryTake(at(1_000_014), 1));
    try std.testing.expect(bucket.tryTake(at(1_000_015), 1));
    var huge: solution.TokenBucket = .init(std.math.maxInt(u32), ns(1), at(0));
    try std.testing.expect(huge.tryTake(at(0), std.math.maxInt(u32)));
    huge.refill(at(std.math.maxInt(i64)));
    try std.testing.expectEqual(@as(u32, std.math.maxInt(u32)), huge.tokens);
}

test "TokenBucket ignores time going backwards" {
    var bucket: solution.TokenBucket = .init(2, ns(10), at(1000));
    try std.testing.expect(bucket.tryTake(at(1000), 2));
    try std.testing.expect(!bucket.tryTake(at(500), 1));
    try std.testing.expectEqual(at(1000), bucket.last);
    try std.testing.expect(bucket.tryTake(at(1010), 1));
}

test "TokenBucket.waitTime reports when tokens will be ready" {
    var bucket: solution.TokenBucket = .init(4, ns(100), at(0));
    try std.testing.expectEqual(@as(?Duration, .zero), bucket.waitTime(at(0), 4));
    try std.testing.expectEqual(@as(?Duration, null), bucket.waitTime(at(0), 5));
    try std.testing.expect(bucket.tryTake(at(0), 4));
    try std.testing.expectEqual(@as(?Duration, ns(100)), bucket.waitTime(at(0), 1));
    try std.testing.expectEqual(@as(?Duration, ns(270)), bucket.waitTime(at(30), 3));
    try std.testing.expectEqual(@as(?Duration, ns(90)), bucket.waitTime(at(110), 2));
    try std.testing.expectEqual(@as(u32, 1), bucket.tokens);
    try std.testing.expectEqual(@as(?Duration, .zero), bucket.waitTime(at(110), 1));
    try std.testing.expectEqual(@as(?Duration, ns(120)), bucket.waitTime(at(80), 2));
}

test "TokenBucket.take waits for tokens on the real clock" {
    var bucket: solution.TokenBucket = .init(2, ms(20), Io.Clock.awake.now(io));
    const start = Io.Clock.awake.now(io);
    try bucket.take(io, 2);
    try bucket.take(io, 1);
    try bucket.take(io, 2);
    try std.testing.expect(since(start).nanoseconds >= ms(60).nanoseconds);
    try std.testing.expect(since(start).nanoseconds < ms(60).nanoseconds + slack.nanoseconds);
    try std.testing.expectEqual(@as(u32, 0), bucket.tokens);
    try std.testing.expectError(error.TooMany, bucket.take(io, 3));
}
