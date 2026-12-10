const std = @import("std");
const solution = @import("solution.zig");

const io = std.testing.io;
const gpa = std.testing.allocator;
const Io = std.Io;
const net = std.Io.net;
const Duration = Io.Duration;
const Store = solution.Store;

fn ms(n: i64) Duration {
    return .fromMilliseconds(n);
}

/// A timestamp `n` milliseconds after an arbitrary start.
fn at(n: i64) Io.Timestamp {
    return .fromNanoseconds(@as(i96, 1_000_000_000_000) + @as(i96, n) * std.time.ns_per_ms);
}

fn since(start: Io.Timestamp) Duration {
    return start.untilNow(io, .awake);
}

/// Runs `line` at `now_ms` and checks the response and the action.
fn expectExecute(store: *Store, line: []const u8, now_ms: i64, expected: []const u8, action: solution.Action) !void {
    var buffer: [512]u8 = undefined;
    var out: Io.Writer = .fixed(&buffer);
    const result = try solution.execute(store, io, line, at(now_ms), &out);
    try std.testing.expectEqualStrings(expected, out.buffered());
    try std.testing.expectEqual(action, result);
}

fn expectResponse(store: *Store, line: []const u8, now_ms: i64, expected: []const u8) !void {
    try expectExecute(store, line, now_ms, expected, .keep_open);
}

test "store sets, gets, overwrites and deletes copies" {
    var store: Store = .init(gpa);
    defer store.deinit();
    var key = "name".*;
    var value = "zig".*;
    try store.set(io, &key, &value, at(0), null);
    // The store keeps its own copies.
    key[0] = 'X';
    value[0] = 'X';
    var buffer: [solution.max_value_len]u8 = undefined;
    try std.testing.expectEqualStrings("zig", (try store.get(io, "name", at(1), &buffer)).?);
    try store.set(io, "name", "ziggy", at(2), null);
    try std.testing.expectEqualStrings("ziggy", (try store.get(io, "name", at(3), &buffer)).?);
    try std.testing.expectEqual(@as(?[]u8, null), try store.get(io, "Xame", at(4), &buffer));
    try std.testing.expect(try store.del(io, "name", at(5)));
    try std.testing.expect(!try store.del(io, "name", at(6)));
    try std.testing.expectEqual(@as(?[]u8, null), try store.get(io, "name", at(7), &buffer));
    try std.testing.expectEqual(Store.Stats{ .keys = 0, .hits = 2, .misses = 2, .expired = 0 }, try store.stats(io, at(8)));
}

test "store checks lengths" {
    var store: Store = .init(gpa);
    defer store.deinit();
    const long: [solution.max_value_len + 1]u8 = @splat('k');
    try store.set(io, long[0..solution.max_key_len], long[0..solution.max_value_len], at(0), null);
    try std.testing.expectError(error.KeyTooLong, store.set(io, long[0 .. solution.max_key_len + 1], "v", at(0), null));
    try std.testing.expectError(error.ValueTooLong, store.set(io, "k", &long, at(0), null));
    var buffer: [solution.max_value_len]u8 = undefined;
    try std.testing.expectEqualStrings(long[0..solution.max_value_len], (try store.get(io, long[0..solution.max_key_len], at(1), &buffer)).?);
    try std.testing.expectEqual(@as(usize, 1), (try store.stats(io, at(2))).keys);
}

test "entries expire at their deadline" {
    var store: Store = .init(gpa);
    defer store.deinit();
    var buffer: [solution.max_value_len]u8 = undefined;
    try store.set(io, "session", "abc", at(1000), ms(100));
    try std.testing.expectEqualStrings("abc", (try store.get(io, "session", at(1099), &buffer)).?);
    try std.testing.expectEqual(@as(?[]u8, null), try store.get(io, "session", at(1100), &buffer));
    // A new SET replaces the deadline; one without a ttl never expires.
    try store.set(io, "session", "def", at(2000), ms(10));
    try store.set(io, "session", "ghi", at(2001), null);
    try std.testing.expectEqualStrings("ghi", (try store.get(io, "session", at(999_999), &buffer)).?);
    try store.set(io, "gone", "x", at(3000), ms(5));
    try std.testing.expect(!try store.del(io, "gone", at(3005)));
    try std.testing.expectEqual(Store.Stats{ .keys = 1, .hits = 2, .misses = 1, .expired = 2 }, try store.stats(io, at(3006)));
}

test "stats removes every expired entry" {
    var store: Store = .init(gpa);
    defer store.deinit();
    var name: [8]u8 = undefined;
    for (0..20) |i| {
        const key = try std.fmt.bufPrint(&name, "k{d}", .{i});
        try store.set(io, key, "v", at(0), if (i % 2 == 0) ms(@intCast(10 + i)) else null);
    }
    try std.testing.expectEqual(Store.Stats{ .keys = 20, .hits = 0, .misses = 0, .expired = 0 }, try store.stats(io, at(9)));
    try std.testing.expectEqual(Store.Stats{ .keys = 15, .hits = 0, .misses = 0, .expired = 5 }, try store.stats(io, at(19)));
    try std.testing.expectEqual(Store.Stats{ .keys = 10, .hits = 0, .misses = 0, .expired = 10 }, try store.stats(io, at(100)));
    try std.testing.expectEqual(@as(u32, 10), store.map.count());
}

test "store leaks nothing when allocation fails" {
    var failing: std.testing.FailingAllocator = .init(gpa, .{});
    var store: Store = .init(failing.allocator());
    defer store.deinit();
    try store.set(io, "kept", "value", at(0), null);
    for (0..4) |fail_index| {
        failing.fail_index = failing.alloc_index + fail_index;
        if (store.set(io, "new", "value", at(0), null)) |_| {
            try std.testing.expect(try store.del(io, "new", at(0)));
        } else |err| try std.testing.expectEqual(error.OutOfMemory, err);
    }
    var buffer: [solution.max_value_len]u8 = undefined;
    try std.testing.expectEqualStrings("value", (try store.get(io, "kept", at(1), &buffer)).?);
    try std.testing.expectEqual(@as(?[]u8, null), try store.get(io, "new", at(1), &buffer));
}

fn hammer(store: *Store, worker: usize, failures: *std.atomic.Value(u32)) void {
    hammerOrFail(store, worker) catch {
        _ = failures.fetchAdd(1, .monotonic);
    };
}

fn hammerOrFail(store: *Store, worker: usize) !void {
    var key: [16]u8 = undefined;
    var value: [16]u8 = undefined;
    var buffer: [solution.max_value_len]u8 = undefined;
    for (0..200) |i| {
        const k = try std.fmt.bufPrint(&key, "w{d}-{d}", .{ worker, i });
        const v = try std.fmt.bufPrint(&value, "{d}", .{i * worker});
        try store.set(io, k, v, at(0), null);
        try std.testing.expectEqualStrings(v, (try store.get(io, k, at(0), &buffer)).?);
    }
}

test "store is safe to share between tasks" {
    var store: Store = .init(gpa);
    defer store.deinit();
    var group: Io.Group = .init;
    defer group.cancel(io);
    var failures: std.atomic.Value(u32) = .init(0);
    for (0..4) |worker| try group.concurrent(io, hammer, .{ &store, worker, &failures });
    try group.await(io);
    try std.testing.expectEqual(@as(u32, 0), failures.load(.monotonic));
    try std.testing.expectEqual(Store.Stats{ .keys = 800, .hits = 800, .misses = 0, .expired = 0 }, try store.stats(io, at(0)));
}

test "execute runs the commands" {
    var store: Store = .init(gpa);
    defer store.deinit();
    try expectResponse(&store, "GET color", 0, "NOT_FOUND\n");
    try expectResponse(&store, "SET color blue", 0, "OK\n");
    try expectResponse(&store, "GET color", 0, "VALUE blue\n");
    try expectResponse(&store, "SET   color    green  ", 0, "OK\n");
    try expectResponse(&store, "GET color", 0, "VALUE green\n");
    try expectResponse(&store, "STATS", 0, "STATS keys=1 hits=2 misses=1 expired=0\n");
    try expectResponse(&store, "DEL color", 0, "DELETED\n");
    try expectResponse(&store, "DEL color", 0, "NOT_FOUND\n");
    try expectResponse(&store, "STATS", 0, "STATS keys=0 hits=2 misses=1 expired=0\n");
    try expectExecute(&store, "QUIT", 0, "BYE\n", .close);
}

test "execute applies ttls in milliseconds" {
    var store: Store = .init(gpa);
    defer store.deinit();
    try expectResponse(&store, "SET token t1 250", 0, "OK\n");
    try expectResponse(&store, "GET token", 249, "VALUE t1\n");
    try expectResponse(&store, "GET token", 250, "NOT_FOUND\n");
    try expectResponse(&store, "SET a 1 10", 300, "OK\n");
    try expectResponse(&store, "SET b 2 4294967295", 300, "OK\n");
    try expectResponse(&store, "STATS", 310, "STATS keys=1 hits=1 misses=1 expired=2\n");
    try expectResponse(&store, "GET b", 1_000_000, "VALUE 2\n");
}

test "execute answers mistakes with errors" {
    var store: Store = .init(gpa);
    defer store.deinit();
    try expectResponse(&store, "", 0, "ERROR empty command\n");
    try expectResponse(&store, "   ", 0, "ERROR empty command\n");
    try expectResponse(&store, "PING", 0, "ERROR unknown command\n");
    try expectResponse(&store, "get a", 0, "ERROR unknown command\n");
    try expectResponse(&store, "GET", 0, "ERROR usage\n");
    try expectResponse(&store, "GET a b", 0, "ERROR usage\n");
    try expectResponse(&store, "SET a", 0, "ERROR usage\n");
    try expectResponse(&store, "SET a b 10 extra", 0, "ERROR usage\n");
    try expectResponse(&store, "SET a b 10 extra more", 0, "ERROR usage\n");
    try expectResponse(&store, "DEL", 0, "ERROR usage\n");
    try expectResponse(&store, "STATS now", 0, "ERROR usage\n");
    try expectResponse(&store, "QUIT now", 0, "ERROR usage\n");
    try expectResponse(&store, "SET a b 0", 0, "ERROR invalid ttl\n");
    try expectResponse(&store, "SET a b -5", 0, "ERROR invalid ttl\n");
    try expectResponse(&store, "SET a b 1s", 0, "ERROR invalid ttl\n");
    try expectResponse(&store, "SET a b 4294967296", 0, "ERROR invalid ttl\n");
    try expectResponse(&store, "SET " ++ @as([65]u8, @splat('k')) ++ " v", 0, "ERROR key too long\n");
    try expectResponse(&store, "SET k " ++ @as([257]u8, @splat('v')), 0, "ERROR value too long\n");
    // Nothing was stored and no lookup was counted.
    try expectResponse(&store, "STATS", 0, "STATS keys=0 hits=0 misses=0 expired=0\n");
}

/// Shuts `stream` down after ten seconds, so that a stuck server fails the test instead of
/// hanging it.
fn watchdog(stream: net.Stream) Io.Cancelable!void {
    try io.sleep(.fromSeconds(10), .awake);
    stream.shutdown(io, .both) catch {};
}

const no_retry: solution.RetryPolicy = .{ .attempts = 1, .base = ms(1), .cap = ms(1) };

/// A test client with a watchdog; it must not move after `open`.
const TestClient = struct {
    client: solution.Client,
    guard: Io.Future(Io.Cancelable!void),

    fn open(self: *TestClient, port: u16) !void {
        var prng: std.Random.DefaultPrng = .init(1);
        try self.client.connect(io, port, no_retry, prng.random());
        self.guard = io.concurrent(watchdog, .{self.client.stream}) catch |err| {
            self.client.close(io);
            return err;
        };
    }

    fn close(self: *TestClient) void {
        self.guard.cancel(io) catch {};
        self.client.close(io);
    }

    fn expectCall(self: *TestClient, command: []const u8, expected: []const u8) !void {
        try std.testing.expectEqualStrings(expected, try self.client.call(command));
    }

    /// Expects the server to close the connection within three seconds.
    fn expectClosed(self: *TestClient) !void {
        const start = Io.Clock.awake.now(io);
        const line = self.client.reader.interface.takeDelimiter('\n') catch |err| switch (err) {
            error.ReadFailed => null,
            else => return err,
        };
        try std.testing.expectEqual(@as(?[]u8, null), line);
        try std.testing.expect(since(start).nanoseconds < Duration.fromSeconds(3).nanoseconds);
    }
};

/// Polls `counter` until it reaches `expected`, for at most five seconds.
fn waitFor(counter: *std.atomic.Value(u64), expected: u64) !void {
    const start = Io.Clock.awake.now(io);
    while (counter.load(.monotonic) != expected) {
        if (since(start).nanoseconds > Duration.fromSeconds(5).nanoseconds) return error.TestTimedOut;
        try io.sleep(ms(1), .awake);
    }
}

test "the server answers commands over TCP" {
    var store: Store = .init(gpa);
    defer store.deinit();
    var server: solution.Server = try .listen(io, 0, &store, .fromSeconds(10));
    defer server.deinit(io);
    try std.testing.expect(server.port() != 0);
    try std.testing.expectEqual([4]u8{ 127, 0, 0, 1 }, server.listener.socket.address.ip4.bytes);
    var running = try io.concurrent(solution.Server.run, .{ &server, io });
    defer running.cancel(io) catch {};

    var client: TestClient = undefined;
    try client.open(server.port());
    defer client.close();
    try client.expectCall("SET lang zig", "OK");
    try client.expectCall("GET lang", "VALUE zig");
    try client.expectCall("SET lang", "ERROR usage");
    try client.expectCall("DEL lang", "DELETED");
    try client.expectCall("GET lang", "NOT_FOUND");
    try client.expectCall("STATS", "STATS keys=0 hits=1 misses=1 expired=0");
    try client.expectCall("QUIT", "BYE");
    try client.expectClosed();
    try waitFor(&server.active, 0);
    try std.testing.expectEqual(@as(u64, 1), server.accepted.load(.monotonic));
}

test "clients share one store at the same time" {
    var store: Store = .init(gpa);
    defer store.deinit();
    var server: solution.Server = try .listen(io, 0, &store, .fromSeconds(10));
    defer server.deinit(io);
    var running = try io.concurrent(solution.Server.run, .{ &server, io });
    defer running.cancel(io) catch {};

    var clients: [4]TestClient = undefined;
    var opened: usize = 0;
    defer for (clients[0..opened]) |*client| client.close();
    for (&clients) |*client| {
        try client.open(server.port());
        opened += 1;
    }
    try waitFor(&server.active, 4);
    var command: [32]u8 = undefined;
    var expected: [32]u8 = undefined;
    for (&clients, 0..) |*client, i| try client.expectCall(try std.fmt.bufPrint(&command, "SET client{d} {d}", .{ i, i * 10 }), "OK");
    for (&clients, 0..) |*client, i| {
        const other = (i + 1) % clients.len;
        try client.expectCall(
            try std.fmt.bufPrint(&command, "GET client{d}", .{other}),
            try std.fmt.bufPrint(&expected, "VALUE {d}", .{other * 10}),
        );
    }
    try clients[0].expectCall("STATS", "STATS keys=4 hits=4 misses=0 expired=0");
}

test "values expire on the server clock" {
    var store: Store = .init(gpa);
    defer store.deinit();
    var server: solution.Server = try .listen(io, 0, &store, .fromSeconds(10));
    defer server.deinit(io);
    var running = try io.concurrent(solution.Server.run, .{ &server, io });
    defer running.cancel(io) catch {};

    var client: TestClient = undefined;
    try client.open(server.port());
    defer client.close();
    try client.expectCall("SET short x 40", "OK");
    try client.expectCall("SET long y 60000", "OK");
    try client.expectCall("GET short", "VALUE x");
    try io.sleep(ms(60), .awake);
    try client.expectCall("GET short", "NOT_FOUND");
    try client.expectCall("GET long", "VALUE y");
    try client.expectCall("STATS", "STATS keys=1 hits=2 misses=1 expired=1");
}

test "idle and misbehaving clients are disconnected" {
    var store: Store = .init(gpa);
    defer store.deinit();
    var server: solution.Server = try .listen(io, 0, &store, ms(100));
    defer server.deinit(io);
    var running = try io.concurrent(solution.Server.run, .{ &server, io });
    defer running.cancel(io) catch {};

    var idle: TestClient = undefined;
    try idle.open(server.port());
    defer idle.close();
    try idle.expectCall("SET a 1", "OK");
    const start = Io.Clock.awake.now(io);
    try std.testing.expectEqualStrings("ERROR idle timeout", (try idle.client.reader.interface.takeDelimiter('\n')).?);
    try std.testing.expect(since(start).nanoseconds >= ms(80).nanoseconds);
    try idle.expectClosed();

    var flooder: TestClient = undefined;
    try flooder.open(server.port());
    defer flooder.close();
    const flood: [2048]u8 = @splat('x');
    try flooder.client.writer.interface.writeAll(&flood);
    try flooder.client.writer.interface.flush();
    try std.testing.expectEqualStrings("ERROR line too long", (try flooder.client.reader.interface.takeDelimiter('\n')).?);
    try flooder.expectClosed();

    try waitFor(&server.active, 0);
    try std.testing.expectEqual(@as(u64, 1), server.timed_out.load(.monotonic));
    try std.testing.expectEqual(@as(u64, 2), server.accepted.load(.monotonic));
}

test "canceling run closes every connection" {
    var store: Store = .init(gpa);
    defer store.deinit();
    var server: solution.Server = try .listen(io, 0, &store, .fromSeconds(10));
    defer server.deinit(io);
    var running = try io.concurrent(solution.Server.run, .{ &server, io });
    var canceled = false;
    defer if (!canceled) running.cancel(io) catch {};

    var clients: [3]TestClient = undefined;
    var opened: usize = 0;
    defer for (clients[0..opened]) |*client| client.close();
    for (&clients) |*client| {
        try client.open(server.port());
        opened += 1;
        try client.expectCall("GET x", "NOT_FOUND");
    }
    // Give every connection task time to block on its next read.
    try io.sleep(ms(20), .awake);
    try std.testing.expectEqual(@as(u64, 3), server.active.load(.monotonic));

    canceled = true;
    try std.testing.expectError(error.Canceled, running.cancel(io));
    try std.testing.expectEqual(@as(u64, 0), server.active.load(.monotonic));
    for (&clients) |*client| try client.expectClosed();
}

test "the retry delay grows exponentially with full jitter" {
    const policy: solution.RetryPolicy = .{ .attempts = 10, .base = ms(10), .cap = ms(25) };
    var prng: std.Random.DefaultPrng = .init(42);
    var expected_prng = prng;
    const ceilings = [_]u64{ 10, 20, 25, 25, 25 };
    for (ceilings, 1..) |ceiling, retry| {
        const expected = expected_prng.random().uintAtMost(u64, ceiling * std.time.ns_per_ms);
        try std.testing.expectEqual(@as(i96, expected), policy.delay(prng.random(), @intCast(retry)).nanoseconds);
    }
    // Shifts that overflow 64 bits hit the cap as well.
    for (35..70) |retry| {
        const expected = expected_prng.random().uintAtMost(u64, 25 * std.time.ns_per_ms);
        try std.testing.expectEqual(@as(i96, expected), policy.delay(prng.random(), @intCast(retry)).nanoseconds);
    }
    const huge = policy.delay(prng.random(), 1000);
    try std.testing.expectEqual(@as(i96, expected_prng.random().uintAtMost(u64, 25 * std.time.ns_per_ms)), huge.nanoseconds);
    const zero: solution.RetryPolicy = .{ .attempts = 3, .base = .zero, .cap = ms(25) };
    for (1..70) |retry| try std.testing.expectEqual(@as(i96, 0), zero.delay(prng.random(), @intCast(retry)).nanoseconds);
}

/// Returns a loopback port that nothing listens on right now.
fn freePort() !u16 {
    const address: net.IpAddress = .{ .ip4 = .loopback(0) };
    var listener = try address.listen(io, .{});
    defer listener.deinit(io);
    return listener.socket.address.getPort();
}

test "connectWithRetry gives up after the last attempt" {
    const port = try freePort();
    const policy: solution.RetryPolicy = .{ .attempts = 4, .base = ms(10), .cap = ms(15) };
    var prng: std.Random.DefaultPrng = .init(7);
    var expected_prng = prng;
    var sleeps: i96 = 0;
    for ([_]u64{ 10, 15, 15 }) |ceiling| sleeps += expected_prng.random().uintAtMost(u64, ceiling * std.time.ns_per_ms);

    const start = Io.Clock.awake.now(io);
    try std.testing.expectError(error.ConnectionRefused, solution.connectWithRetry(io, port, policy, prng.random()));
    const elapsed = since(start).nanoseconds;
    try std.testing.expect(elapsed >= sleeps);
    try std.testing.expect(elapsed < sleeps + Duration.fromSeconds(2).nanoseconds);
    // Exactly three delays were drawn.
    try std.testing.expectEqual(expected_prng.random().int(u64), prng.random().int(u64));

    var once: std.Random.DefaultPrng = .init(7);
    try std.testing.expectError(error.ConnectionRefused, solution.connectWithRetry(io, port, no_retry, once.random()));
    try std.testing.expectEqual(std.Random.DefaultPrng.init(7).s, once.s);
}

/// Records the sleeps and connection attempts made through `fake_io`.
const Recorder = struct {
    var connects: u32 = 0;
    var sleeps: [16]Io.Timeout = undefined;
    var sleep_count: usize = 0;

    fn sleep(_: ?*anyopaque, timeout: Io.Timeout) Io.Cancelable!void {
        sleeps[sleep_count] = timeout;
        sleep_count += 1;
    }

    fn netConnectIp(_: ?*anyopaque, _: *const net.IpAddress, _: net.IpAddress.ConnectOptions) net.IpAddress.ConnectError!net.Socket {
        connects += 1;
        return error.ConnectionRefused;
    }

    const vtable: Io.VTable = blk: {
        var v = Io.failing.vtable.*;
        v.sleep = sleep;
        v.netConnectIp = netConnectIp;
        break :blk v;
    };
    const fake_io: Io = .{ .userdata = null, .vtable = &vtable };
};

test "connectWithRetry sleeps the policy's delays between attempts" {
    const policy: solution.RetryPolicy = .{ .attempts = 6, .base = ms(100), .cap = ms(1000) };
    var prng: std.Random.DefaultPrng = .init(99);
    var expected_prng = prng;
    Recorder.connects = 0;
    Recorder.sleep_count = 0;
    try std.testing.expectError(error.ConnectionRefused, solution.connectWithRetry(Recorder.fake_io, 5555, policy, prng.random()));
    try std.testing.expectEqual(@as(u32, 6), Recorder.connects);
    try std.testing.expectEqual(@as(usize, 5), Recorder.sleep_count);
    for (Recorder.sleeps[0..5], [_]u64{ 100, 200, 400, 800, 1000 }) |timeout, ceiling| {
        const expected = expected_prng.random().uintAtMost(u64, ceiling * std.time.ns_per_ms);
        try std.testing.expectEqual(Io.Clock.awake, timeout.duration.clock);
        try std.testing.expectEqual(@as(i96, expected), timeout.duration.raw.nanoseconds);
    }
}

fn connectLater(client: *solution.Client, port: u16) !void {
    var prng: std.Random.DefaultPrng = .init(3);
    const policy: solution.RetryPolicy = .{ .attempts = 200, .base = ms(2), .cap = ms(10) };
    try client.connect(io, port, policy, prng.random());
}

test "a client retries until the server comes up" {
    const port = try freePort();
    var client: solution.Client = undefined;
    var connecting = try io.concurrent(connectLater, .{ &client, port });
    var pending = true;
    defer if (pending) {
        if (connecting.cancel(io)) |_| client.close(io) else |_| {}
    };
    try io.sleep(ms(40), .awake);

    var store: Store = .init(gpa);
    defer store.deinit();
    var server = solution.Server.listen(io, port, &store, .fromSeconds(10)) catch |err| switch (err) {
        // Something else took the port in the meantime.
        error.AddressInUse => return error.SkipZigTest,
        else => return err,
    };
    defer server.deinit(io);
    try std.testing.expectEqual(port, server.port());
    var running = try io.concurrent(solution.Server.run, .{ &server, io });
    defer running.cancel(io) catch {};

    pending = false;
    try connecting.await(io);
    // Closing the client before canceling the server lets its connection task finish on its own.
    defer client.close(io);
    var guard = try io.concurrent(watchdog, .{client.stream});
    defer guard.cancel(io) catch {};
    try std.testing.expectEqualStrings("OK", try client.call("SET up yes"));
    try std.testing.expectEqualStrings("VALUE yes", try client.call("GET up"));
}
