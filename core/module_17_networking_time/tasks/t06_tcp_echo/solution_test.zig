const std = @import("std");
const solution = @import("solution.zig");

const io = std.testing.io;
const gpa = std.testing.allocator;
const net = std.Io.net;

fn pattern(len: usize) ![]u8 {
    const bytes = try gpa.alloc(u8, len);
    for (bytes, 0..) |*b, i| b.* = @truncate(i *% 31 +% 7);
    return bytes;
}

fn connect(port: u16) !net.Stream {
    const address: net.IpAddress = .{ .ip4 = .loopback(port) };
    return address.connect(io, .{ .mode = .stream });
}

/// Shuts `stream` down after five seconds, so that a missing flush or shutdown fails the test
/// instead of hanging it.
fn watchdog(stream: net.Stream) std.Io.Cancelable!void {
    try io.sleep(.fromSeconds(5), .awake);
    stream.shutdown(io, .both) catch {};
}

/// Sends `parts` one flush at a time, ends the sending side and returns everything read back.
fn sendParts(port: u16, parts: []const []const u8) ![]u8 {
    const stream = try connect(port);
    defer stream.close(io);
    var guard = try io.concurrent(watchdog, .{stream});
    defer guard.cancel(io) catch {};
    var write_buffer: [64]u8 = undefined;
    var writer = stream.writer(io, &write_buffer);
    for (parts) |part| {
        try writer.interface.writeAll(part);
        try writer.interface.flush();
    }
    try stream.shutdown(io, .send);
    var read_buffer: [256]u8 = undefined;
    var reader = stream.reader(io, &read_buffer);
    return reader.interface.allocRemaining(gpa, .unlimited);
}

/// Accepts one connection, reads it to the end and answers with `reply`.
fn replyServer(server: *net.Server, reply: []const u8, received: *usize) !void {
    const stream = try server.accept(io);
    defer stream.close(io);
    var guard = try io.concurrent(watchdog, .{stream});
    defer guard.cancel(io) catch {};
    var read_buffer: [256]u8 = undefined;
    var reader = stream.reader(io, &read_buffer);
    received.* = try reader.interface.discardRemaining();
    var write_buffer: [256]u8 = undefined;
    var writer = stream.writer(io, &write_buffer);
    try writer.interface.writeAll(reply);
    try writer.interface.flush();
}

fn listenLoopback() !net.Server {
    const address: net.IpAddress = .{ .ip4 = .loopback(0) };
    return address.listen(io, .{});
}

/// Runs `roundTrip` but cancels it after ten seconds, so that a hang fails the test.
fn roundTripBounded(message: []const u8, buffer: []u8) !solution.RoundTrip {
    const Race = union(enum) {
        done: solution.RoundTripError!solution.RoundTrip,
        expired: std.Io.Cancelable!void,
    };
    var results: [2]Race = undefined;
    var select: std.Io.Select(Race) = .init(io, &results);
    defer select.cancelDiscard();
    try select.concurrent(.done, solution.roundTrip, .{ io, message, buffer });
    try select.concurrent(.expired, std.Io.sleep, .{ io, .fromSeconds(10), .awake });
    return switch (try select.await()) {
        .done => |result| result,
        .expired => error.TestTimedOut,
    };
}

test "listen binds the loopback address with an assigned port" {
    var a: solution.EchoServer = try .listen(io);
    defer a.deinit(io);
    var b: solution.EchoServer = try .listen(io);
    defer b.deinit(io);
    try std.testing.expect(a.server.socket.address == .ip4);
    try std.testing.expectEqual([4]u8{ 127, 0, 0, 1 }, a.server.socket.address.ip4.bytes);
    try std.testing.expect(a.port() != 0);
    try std.testing.expectEqual(a.server.socket.address.getPort(), a.port());
    try std.testing.expect(a.port() != b.port());
}

test "serveOne echoes everything the client sends" {
    var server: solution.EchoServer = try .listen(io);
    defer server.deinit(io);
    var serving = try io.concurrent(solution.EchoServer.serveOne, .{ &server, io });
    defer _ = serving.cancel(io) catch {};
    const reply = try sendParts(server.port(), &.{ "hello, ", "echo", "\n", "server" });
    defer gpa.free(reply);
    try std.testing.expectEqualStrings("hello, echo\nserver", reply);
    try std.testing.expectEqual(@as(u64, 18), try serving.await(io));
}

test "serveOne handles an empty connection and serves again" {
    var server: solution.EchoServer = try .listen(io);
    defer server.deinit(io);
    for ([_][]const u8{ "", "x", "second client" }) |message| {
        var serving = try io.concurrent(solution.EchoServer.serveOne, .{ &server, io });
        defer _ = serving.cancel(io) catch {};
        const reply = try sendParts(server.port(), &.{message});
        defer gpa.free(reply);
        try std.testing.expectEqualStrings(message, reply);
        try std.testing.expectEqual(@as(u64, message.len), try serving.await(io));
    }
}

test "serveOne echoes more than its buffers hold" {
    var server: solution.EchoServer = try .listen(io);
    defer server.deinit(io);
    var serving = try io.concurrent(solution.EchoServer.serveOne, .{ &server, io });
    defer _ = serving.cancel(io) catch {};
    const message = try pattern(20_000);
    defer gpa.free(message);
    const reply = try sendParts(server.port(), &.{ message[0..7000], message[7000..] });
    defer gpa.free(reply);
    try std.testing.expectEqualSlices(u8, message, reply);
    try std.testing.expectEqual(@as(u64, 20_000), try serving.await(io));
}

test "serveOne stops when canceled while waiting for a client" {
    var server: solution.EchoServer = try .listen(io);
    defer server.deinit(io);
    var serving = try io.concurrent(solution.EchoServer.serveOne, .{ &server, io });
    try io.sleep(.fromMilliseconds(10), .awake);
    try std.testing.expectError(error.Canceled, serving.cancel(io));
}

test "echoClient sends, ends its side and reads the whole reply" {
    var server = try listenLoopback();
    defer server.deinit(io);
    var received: usize = 0;
    var serving = try io.concurrent(replyServer, .{ &server, "a reply that differs", &received });
    defer serving.cancel(io) catch {};
    var buffer: [64]u8 = undefined;
    const reply = try solution.echoClient(io, server.socket.address.getPort(), "twelve bytes", &buffer);
    try std.testing.expectEqualStrings("a reply that differs", reply);
    try serving.await(io);
    try std.testing.expectEqual(@as(usize, 12), received);
}

test "echoClient fills its buffer exactly" {
    var server = try listenLoopback();
    defer server.deinit(io);
    var received: usize = 0;
    var serving = try io.concurrent(replyServer, .{ &server, "0123456789", &received });
    defer serving.cancel(io) catch {};
    var buffer: [10]u8 = undefined;
    const reply = try solution.echoClient(io, server.socket.address.getPort(), "", &buffer);
    try std.testing.expectEqualStrings("0123456789", reply);
    try serving.await(io);
    try std.testing.expectEqual(@as(usize, 0), received);
}

test "echoClient rejects a reply longer than its buffer" {
    var server = try listenLoopback();
    defer server.deinit(io);
    var received: usize = 0;
    var serving = try io.concurrent(replyServer, .{ &server, "0123456789A", &received });
    defer serving.cancel(io) catch {};
    var buffer: [10]u8 = undefined;
    try std.testing.expectError(error.StreamTooLong, solution.echoClient(io, server.socket.address.getPort(), "abc", &buffer));
    try serving.await(io);
}

test "echoClient reports a refused connection" {
    var server = try listenLoopback();
    const port = server.socket.address.getPort();
    server.deinit(io);
    var buffer: [10]u8 = undefined;
    try std.testing.expectError(error.ConnectionRefused, solution.echoClient(io, port, "abc", &buffer));
}

test "roundTrip echoes messages of every size" {
    const big = try pattern(48 * 1024);
    defer gpa.free(big);
    const buffer = try gpa.alloc(u8, 64 * 1024);
    defer gpa.free(buffer);
    for ([_][]const u8{ "", "a", "hello over loopback", big }) |message| {
        const result = try roundTripBounded(message, buffer);
        try std.testing.expectEqualSlices(u8, message, result.reply);
        try std.testing.expectEqual(@as(u64, message.len), result.served);
    }
}

test "roundTrip reports a too small buffer and stops the server" {
    var buffer: [4]u8 = undefined;
    try std.testing.expectError(error.StreamTooLong, roundTripBounded("longer than four", &buffer));
}

test "roundTrip needs concurrency" {
    var single: std.Io.Threaded = .init_single_threaded;
    var buffer: [4]u8 = undefined;
    try std.testing.expectError(error.ConcurrencyUnavailable, solution.roundTrip(single.io(), "abc", &buffer));
}
