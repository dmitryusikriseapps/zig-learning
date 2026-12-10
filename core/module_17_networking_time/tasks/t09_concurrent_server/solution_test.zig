const std = @import("std");
const solution = @import("solution.zig");

const io = std.testing.io;
const Io = std.Io;
const net = std.Io.net;
const Duration = Io.Duration;

fn ms(n: i64) Duration {
    return .fromMilliseconds(n);
}

fn since(start: Io.Timestamp) Duration {
    return start.untilNow(io, .awake);
}

/// Shuts `stream` down after ten seconds, so that a stuck server fails the test instead of
/// hanging it.
fn watchdog(stream: net.Stream) Io.Cancelable!void {
    try io.sleep(.fromSeconds(10), .awake);
    stream.shutdown(io, .both) catch {};
}

/// A test client; it must not move after `open`.
const Client = struct {
    stream: net.Stream,
    guard: Io.Future(Io.Cancelable!void),
    read_buffer: [256]u8,
    write_buffer: [256]u8,
    reader: net.Stream.Reader,
    writer: net.Stream.Writer,

    fn open(self: *Client, port: u16) !void {
        const address: net.IpAddress = .{ .ip4 = .loopback(port) };
        self.stream = try address.connect(io, .{ .mode = .stream });
        errdefer self.stream.close(io);
        self.guard = try io.concurrent(watchdog, .{self.stream});
        self.reader = self.stream.reader(io, &self.read_buffer);
        self.writer = self.stream.writer(io, &self.write_buffer);
    }

    fn close(self: *Client) void {
        self.guard.cancel(io) catch {};
        self.stream.close(io);
    }

    fn send(self: *Client, line: []const u8) !void {
        try self.writer.interface.print("{s}\n", .{line});
        try self.writer.interface.flush();
    }

    fn expectLine(self: *Client, expected: []const u8) !void {
        const line = try self.reader.interface.takeDelimiter('\n') orelse return error.TestUnexpectedEnd;
        try std.testing.expectEqualStrings(expected, line);
    }

    fn expectEnd(self: *Client) !void {
        const line = self.reader.interface.takeDelimiter('\n') catch |err| switch (err) {
            // A reset connection also counts as closed by the server.
            error.ReadFailed => return,
            else => return err,
        };
        if (line) |text| {
            std.debug.print("unexpected line: {s}\n", .{text});
            return error.TestExpectedEnd;
        }
    }
};

/// Polls `counter` until it reaches `expected`, for at most five seconds.
fn waitFor(counter: *std.atomic.Value(u64), expected: u64) !void {
    const start = Io.Clock.awake.now(io);
    while (counter.load(.monotonic) != expected) {
        if (since(start).nanoseconds > Duration.fromSeconds(5).nanoseconds) {
            std.debug.print("counter is {d}, expected {d}\n", .{ counter.load(.monotonic), expected });
            return error.TestTimedOut;
        }
        try io.sleep(ms(1), .awake);
    }
}

fn expectStat(expected: u64, counter: *std.atomic.Value(u64)) !void {
    try std.testing.expectEqual(expected, counter.load(.monotonic));
}

/// A connected pair of loopback streams.
const Pair = struct {
    listener: net.Server,
    client: net.Stream,
    server: net.Stream,

    fn open() !Pair {
        const address: net.IpAddress = .{ .ip4 = .loopback(0) };
        var listener = try address.listen(io, .{});
        errdefer listener.deinit(io);
        const client = try listener.socket.address.connect(io, .{ .mode = .stream });
        errdefer client.close(io);
        return .{ .listener = listener, .client = client, .server = try listener.accept(io) };
    }

    fn close(self: *Pair) void {
        self.server.close(io);
        self.client.close(io);
        self.listener.deinit(io);
    }
};

test "readLineTimeout reads lines and the end of the stream" {
    var reader: Io.Reader = .fixed("first\nsecond\nlast");
    try std.testing.expectEqualStrings("first", (try solution.readLineTimeout(io, &reader, ms(1000))).?);
    try std.testing.expectEqualStrings("second", (try solution.readLineTimeout(io, &reader, ms(1000))).?);
    try std.testing.expectEqualStrings("last", (try solution.readLineTimeout(io, &reader, ms(1000))).?);
    try std.testing.expectEqual(@as(?[]u8, null), try solution.readLineTimeout(io, &reader, ms(1000)));
}

test "readLineTimeout gives up on a silent peer" {
    var pair: Pair = try .open();
    defer pair.close();
    var guard = try io.concurrent(watchdog, .{pair.client});
    defer guard.cancel(io) catch {};
    var read_buffer: [64]u8 = undefined;
    var reader = pair.server.reader(io, &read_buffer);
    const start = Io.Clock.awake.now(io);
    try std.testing.expectError(error.Timeout, solution.readLineTimeout(io, &reader.interface, ms(30)));
    try std.testing.expect(since(start).nanoseconds >= ms(30).nanoseconds);
    try std.testing.expect(since(start).nanoseconds < Duration.fromSeconds(3).nanoseconds);

    var write_buffer: [64]u8 = undefined;
    var writer = pair.client.writer(io, &write_buffer);
    try writer.interface.writeAll("late\n");
    try writer.interface.flush();
    try std.testing.expectEqualStrings("late", (try solution.readLineTimeout(io, &reader.interface, .fromSeconds(5))).?);
}

test "readLineTimeout needs concurrency" {
    var single: Io.Threaded = .init_single_threaded;
    var reader: Io.Reader = .fixed("line\n");
    try std.testing.expectError(error.ConcurrencyUnavailable, solution.readLineTimeout(single.io(), &reader, ms(10)));
}

test "listen binds an assigned loopback port" {
    var server: solution.LineServer = try .listen(io, ms(250));
    defer server.deinit(io);
    try std.testing.expectEqual([4]u8{ 127, 0, 0, 1 }, server.listener.socket.address.ip4.bytes);
    try std.testing.expect(server.port() != 0);
    try std.testing.expectEqual(ms(250), server.idle_timeout);
    try expectStat(0, &server.stats.accepted);
}

test "run serves many clients at the same time" {
    var server: solution.LineServer = try .listen(io, .fromSeconds(10));
    defer server.deinit(io);
    var running = try io.concurrent(solution.LineServer.run, .{ &server, io });
    defer running.cancel(io) catch {};

    var clients: [8]Client = undefined;
    var opened: usize = 0;
    defer for (clients[0..opened]) |*client| client.close();
    for (&clients) |*client| {
        try client.open(server.port());
        opened += 1;
    }
    try waitFor(&server.stats.active, 8);

    var text: [32]u8 = undefined;
    var expected: [32]u8 = undefined;
    for (0..5) |round| {
        for (&clients, 0..) |*client, i| try client.send(try std.fmt.bufPrint(&text, "client {d} round {d}", .{ i, round }));
        for (&clients, 0..) |*client, i| {
            try client.expectLine(try std.fmt.bufPrint(&expected, "{d}: client {d} round {d}", .{ round + 1, i, round }));
        }
    }
    for (&clients) |*client| {
        try client.send("quit");
        try client.expectLine("bye");
        try client.expectEnd();
    }
    try waitFor(&server.stats.completed, 8);
    try expectStat(8, &server.stats.accepted);
    try expectStat(0, &server.stats.active);
    try expectStat(40, &server.stats.lines);
    try expectStat(0, &server.stats.timed_out);
    try expectStat(0, &server.stats.rejected);
}

test "a client that disconnects ends its task" {
    var server: solution.LineServer = try .listen(io, .fromSeconds(10));
    defer server.deinit(io);
    var running = try io.concurrent(solution.LineServer.run, .{ &server, io });
    defer running.cancel(io) catch {};
    var client: Client = undefined;
    try client.open(server.port());
    try client.send("only line");
    try client.expectLine("1: only line");
    client.close();
    try waitFor(&server.stats.completed, 1);
    try expectStat(0, &server.stats.active);
    try expectStat(1, &server.stats.lines);
}

test "idle clients are disconnected after the idle timeout" {
    var server: solution.LineServer = try .listen(io, ms(150));
    defer server.deinit(io);
    var running = try io.concurrent(solution.LineServer.run, .{ &server, io });
    defer running.cancel(io) catch {};

    var client: Client = undefined;
    try client.open(server.port());
    defer client.close();
    // The timeout restarts for every line, so a slow but steady client stays connected.
    for (0..5) |i| {
        try io.sleep(ms(40), .awake);
        var text: [16]u8 = undefined;
        try client.send(try std.fmt.bufPrint(&text, "tick {d}", .{i}));
        var expected: [16]u8 = undefined;
        try client.expectLine(try std.fmt.bufPrint(&expected, "{d}: tick {d}", .{ i + 1, i }));
    }
    const start = Io.Clock.awake.now(io);
    try client.expectLine("timeout");
    try client.expectEnd();
    try std.testing.expect(since(start).nanoseconds >= ms(100).nanoseconds);
    try waitFor(&server.stats.completed, 1);
    try expectStat(1, &server.stats.timed_out);
    try expectStat(5, &server.stats.lines);
}

test "canceling run shuts every connection down" {
    var server: solution.LineServer = try .listen(io, .fromSeconds(10));
    defer server.deinit(io);
    var running = try io.concurrent(solution.LineServer.run, .{ &server, io });
    var canceled = false;
    defer if (!canceled) running.cancel(io) catch {};

    var clients: [3]Client = undefined;
    var opened: usize = 0;
    defer for (clients[0..opened]) |*client| client.close();
    for (&clients) |*client| {
        try client.open(server.port());
        opened += 1;
    }
    for (&clients) |*client| {
        try client.send("before shutdown");
        try client.expectLine("1: before shutdown");
    }
    try waitFor(&server.stats.active, 3);
    // Give every connection task time to block on its next read.
    try io.sleep(ms(20), .awake);

    const start = Io.Clock.awake.now(io);
    canceled = true;
    try std.testing.expectError(error.Canceled, running.cancel(io));
    try std.testing.expect(since(start).nanoseconds < Duration.fromSeconds(3).nanoseconds);
    // Every connection task has finished when run returns.
    try expectStat(0, &server.stats.active);
    try expectStat(3, &server.stats.completed);
    try expectStat(0, &server.stats.timed_out);
    for (&clients) |*client| {
        try client.expectLine("shutdown");
        try client.expectEnd();
    }
}

test "connections that cannot be started are rejected" {
    var limited: Io.Threaded = .init(std.testing.allocator, .{ .concurrent_limit = .limited(1) });
    defer limited.deinit();
    const limited_io = limited.io();
    var server: solution.LineServer = try .listen(limited_io, .fromSeconds(10));
    defer server.deinit(limited_io);
    // `run` itself takes the only unit of concurrency.
    var running = try limited_io.concurrent(solution.LineServer.run, .{ &server, limited_io });
    defer running.cancel(limited_io) catch {};

    for (0..2) |_| {
        var client: Client = undefined;
        try client.open(server.port());
        defer client.close();
        const start = Io.Clock.awake.now(io);
        try client.expectEnd();
        // The server closes the connection right away; the watchdog would only close it later.
        try std.testing.expect(since(start).nanoseconds < Duration.fromSeconds(3).nanoseconds);
    }
    try waitFor(&server.stats.rejected, 2);
    try expectStat(2, &server.stats.accepted);
    try expectStat(0, &server.stats.active);
    try expectStat(0, &server.stats.completed);
}
