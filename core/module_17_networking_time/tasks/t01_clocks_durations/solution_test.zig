const std = @import("std");
const solution = @import("solution.zig");

const io = std.testing.io;
const Duration = std.Io.Duration;

/// Generous slack for scheduling jitter on a busy machine.
const slack: Duration = .fromSeconds(2);

fn ms(n: i64) Duration {
    return .fromMilliseconds(n);
}

fn plus(a: Duration, b: Duration) Duration {
    return .fromNanoseconds(a.nanoseconds + b.nanoseconds);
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

fn expectClock(expected: []const u8, d: Duration) !void {
    var buffer: [64]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try solution.writeClock(&w, d);
    try std.testing.expectEqualStrings(expected, w.buffered());
}

test "Stopwatch.start reads the clock once" {
    const sw: solution.Stopwatch = .start(io, .awake);
    try std.testing.expectEqual(std.Io.Clock.awake, sw.clock);
    try std.testing.expectEqual(sw.started, sw.last_lap);
    try std.testing.expect(sw.started.nanoseconds > 0);
}

test "Stopwatch measures elapsed time and laps" {
    var sw: solution.Stopwatch = .start(io, .awake);
    try io.sleep(ms(20), .awake);
    const first = sw.lap(io);
    try expectAtLeast(ms(20), first);
    try expectBelow(plus(ms(20), slack), first);
    try io.sleep(ms(10), .awake);
    const second = sw.lap(io);
    try expectAtLeast(ms(10), second);
    const total = sw.elapsed(io);
    try expectAtLeast(plus(first, second), total);
    try expectBelow(plus(ms(30), slack), total);
    try std.testing.expect(sw.last_lap.nanoseconds > sw.started.nanoseconds);
}

test "Stopwatch.elapsed does not start a lap" {
    var sw: solution.Stopwatch = .start(io, .awake);
    try io.sleep(ms(5), .awake);
    _ = sw.elapsed(io);
    try std.testing.expectEqual(sw.started, sw.last_lap);
    try expectAtLeast(ms(5), sw.lap(io));
}

test "Stopwatch uses the clock it was started on" {
    var sw: solution.Stopwatch = .start(io, .cpu_thread);
    try std.testing.expectEqual(std.Io.Clock.cpu_thread, sw.clock);
    try io.sleep(ms(50), .awake);
    // A sleeping thread uses almost no CPU time.
    try expectAtLeast(.zero, sw.elapsed(io));
    try expectBelow(ms(40), sw.elapsed(io));
    try expectBelow(ms(40), sw.lap(io));
}

test "Stopwatch reads time only through io" {
    var sw: solution.Stopwatch = .start(std.Io.failing, .awake);
    try std.testing.expectEqual(std.Io.Timestamp.zero, sw.started);
    try std.testing.expectEqual(Duration.zero, sw.elapsed(std.Io.failing));
    try std.testing.expectEqual(Duration.zero, sw.lap(std.Io.failing));
}

test "sleepMeasured sleeps at least the requested duration" {
    const slept = try solution.sleepMeasured(io, ms(25));
    try expectAtLeast(ms(25), slept);
    try expectBelow(plus(ms(25), slack), slept);
    const nothing = try solution.sleepMeasured(io, .zero);
    try expectBelow(slack, nothing);
}

test "resolution reports supported clocks" {
    const awake = solution.resolution(io, .awake) orelse return error.TestUnexpectedNull;
    try std.testing.expect(awake.nanoseconds > 0);
    try std.testing.expect(awake.nanoseconds <= std.time.ns_per_ms);
    try std.testing.expect(solution.resolution(io, .real) != null);
    try std.testing.expectEqual(@as(?Duration, null), solution.resolution(std.Io.failing, .awake));
}

fn zeroResolution(userdata: ?*anyopaque, clock: std.Io.Clock) std.Io.Clock.ResolutionError!Duration {
    _ = userdata;
    _ = clock;
    return .zero;
}

test "resolution treats a zero resolution as unsupported" {
    var vtable = std.Io.failing.vtable.*;
    vtable.clockResolution = zeroResolution;
    const zero_io: std.Io = .{ .userdata = null, .vtable = &vtable };
    try std.testing.expectEqual(@as(?Duration, null), solution.resolution(zero_io, .awake));
}

test "unixMillis reads the real clock" {
    const now = solution.unixMillis(io);
    // Between 2024-01-01 and 2100-01-01.
    try std.testing.expect(now > 1_704_067_200_000);
    try std.testing.expect(now < 4_102_444_800_000);
    const expected = std.Io.Clock.real.now(io).toMilliseconds();
    try std.testing.expect(expected - now >= 0 and expected - now < 2000);
    try std.testing.expectEqual(@as(i64, 0), solution.unixMillis(std.Io.failing));
}

test "parseDuration reads single units" {
    try std.testing.expectEqual(Duration.fromNanoseconds(7), try solution.parseDuration("7ns"));
    try std.testing.expectEqual(Duration.fromMicroseconds(15), try solution.parseDuration("15us"));
    try std.testing.expectEqual(ms(250), try solution.parseDuration("250ms"));
    try std.testing.expectEqual(Duration.fromSeconds(3), try solution.parseDuration("3s"));
    try std.testing.expectEqual(Duration.fromSeconds(120), try solution.parseDuration("2m"));
    try std.testing.expectEqual(Duration.fromSeconds(3600), try solution.parseDuration("1h"));
    try std.testing.expectEqual(Duration.fromSeconds(2 * 86400), try solution.parseDuration("2d"));
    try std.testing.expectEqual(Duration.zero, try solution.parseDuration("0s"));
}

test "parseDuration adds groups" {
    try std.testing.expectEqual(Duration.fromSeconds(5400), try solution.parseDuration("1h30m"));
    try std.testing.expectEqual(ms(2500), try solution.parseDuration("2s500ms"));
    try std.testing.expectEqual(Duration.fromNanoseconds(3_723_004_005_006), try solution.parseDuration("1h2m3s4ms5us6ns"));
    try std.testing.expectEqual(ms(1500), try solution.parseDuration("500ms500ms500ms"));
    try std.testing.expectEqual(Duration.fromSeconds(90), try solution.parseDuration("30s1m"));
    try std.testing.expectEqual(ms(7), try solution.parseDuration("007ms"));
}

test "parseDuration rejects malformed text" {
    const bad = [_][]const u8{ "", "ms", "5", "10x", "1h30", "1.5s", "-1s", "+1s", " 1s", "1s ", "1 s", "1_000ms", "1S", "1sec", "h1" };
    for (bad) |text| {
        std.testing.expectError(error.InvalidDuration, solution.parseDuration(text)) catch |err| {
            std.debug.print("input: \"{s}\"\n", .{text});
            return err;
        };
    }
}

test "parseDuration rejects durations beyond i64 nanoseconds" {
    try std.testing.expectEqual(Duration.fromNanoseconds(std.math.maxInt(i64)), try solution.parseDuration("9223372036854775807ns"));
    try std.testing.expectError(error.Overflow, solution.parseDuration("9223372036854775808ns"));
    try std.testing.expectError(error.Overflow, solution.parseDuration("18446744073709551616ns"));
    try std.testing.expectError(error.Overflow, solution.parseDuration("106752d"));
    try std.testing.expectError(error.Overflow, solution.parseDuration("18446744073709551615d"));
    try std.testing.expectError(error.Overflow, solution.parseDuration("9223372036854775807ns1ns"));
    try std.testing.expectEqual(Duration.fromSeconds(106751 * 86400), try solution.parseDuration("106751d"));
}

test "writeClock formats hours, minutes, seconds and milliseconds" {
    try expectClock("0:00:00.000", .zero);
    try expectClock("0:00:00.000", .fromNanoseconds(999_999));
    try expectClock("0:00:00.001", .fromNanoseconds(1_999_999));
    try expectClock("0:00:01.500", ms(1500));
    try expectClock("0:01:00.000", .fromSeconds(60));
    try expectClock("1:02:03.004", ms(3_723_004));
    try expectClock("25:00:00.000", .fromSeconds(25 * 3600));
    try expectClock("-0:00:01.500", ms(-1500));
    try expectClock("-10:59:59.999", ms(-(11 * 3600 * 1000 - 1)));
}

test "writeClock reports a full writer" {
    var buffer: [5]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try std.testing.expectError(error.WriteFailed, solution.writeClock(&w, ms(1500)));
}

test "writeStats summarizes samples" {
    var out: std.Io.Writer.Allocating = .init(std.testing.allocator);
    defer out.deinit();
    try solution.writeStats(&out.writer, "get", &.{ ms(3), ms(1), .fromMicroseconds(2500) });
    try solution.writeStats(&out.writer, "set", &.{.fromSeconds(90)});
    try solution.writeStats(&out.writer, "del", &.{});
    try solution.writeStats(&out.writer, "odd", &.{ .fromNanoseconds(1), .fromNanoseconds(2) });
    try solution.writeStats(&out.writer, "neg", &.{ .fromNanoseconds(-3), .fromNanoseconds(-4) });
    try std.testing.expectEqualStrings(
        \\get: n=3 min=1ms avg=2.166ms max=3ms
        \\set: n=1 min=1m30s avg=1m30s max=1m30s
        \\del: n=0
        \\odd: n=2 min=1ns avg=1ns max=2ns
        \\neg: n=2 min=-4ns avg=-3ns max=-3ns
        \\
    , out.written());
}

test "writeStats reports a full writer" {
    var buffer: [8]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buffer);
    try std.testing.expectError(error.WriteFailed, solution.writeStats(&w, "label", &.{ms(1)}));
}
