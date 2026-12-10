const std = @import("std");
const solution = @import("solution.zig");

const io = std.testing.io;
const gpa = std.testing.allocator;
const net = std.Io.net;

/// Shuts `stream` down after five seconds, so that a missing flush fails the test instead of
/// hanging it.
fn watchdog(stream: net.Stream) std.Io.Cancelable!void {
    try io.sleep(.fromSeconds(5), .awake);
    stream.shutdown(io, .both) catch {};
}

fn acceptOne(server: *net.Server) solution.ServeError!u32 {
    const stream = server.accept(io) catch return error.ReadFailed;
    var guard = io.concurrent(watchdog, .{stream}) catch return error.ReadFailed;
    defer guard.cancel(io) catch {};
    return solution.serveConnection(io, stream);
}

/// A loopback server that serves one connection on a concurrent task.
const TestServer = struct {
    server: net.Server,
    serving: std.Io.Future(solution.ServeError!u32),

    fn start(self: *TestServer) !void {
        const address: net.IpAddress = .{ .ip4 = .loopback(0) };
        self.server = try address.listen(io, .{});
        errdefer self.server.deinit(io);
        self.serving = try io.concurrent(acceptOne, .{&self.server});
    }

    fn port(self: *const TestServer) u16 {
        return self.server.socket.address.getPort();
    }

    /// Waits for the served connection to end and returns the number of answered requests.
    fn finish(self: *TestServer) !u32 {
        defer self.server.deinit(io);
        return self.serving.await(io);
    }
};

/// Sends raw request bytes and returns everything the server sends until it closes the connection.
fn exchange(port: u16, request: []const u8) ![]u8 {
    const address: net.IpAddress = .{ .ip4 = .loopback(port) };
    const stream = try address.connect(io, .{ .mode = .stream });
    defer stream.close(io);
    var guard = try io.concurrent(watchdog, .{stream});
    defer guard.cancel(io) catch {};
    var write_buffer: [256]u8 = undefined;
    var writer = stream.writer(io, &write_buffer);
    try writer.interface.writeAll(request);
    try writer.interface.flush();
    var read_buffer: [256]u8 = undefined;
    var reader = stream.reader(io, &read_buffer);
    return reader.interface.allocRemaining(gpa, .unlimited);
}

/// Serves one connection that receives `request` and checks the full response and request count.
fn expectExchange(request: []const u8, expected: []const u8, expected_count: u32) !void {
    var server: TestServer = undefined;
    try server.start();
    const response = exchange(server.port(), request) catch |err| {
        _ = server.finish() catch {};
        return err;
    };
    defer gpa.free(response);
    const count = try server.finish();
    try std.testing.expectEqualStrings(expected, response);
    try std.testing.expectEqual(expected_count, count);
}

test "GET /health answers ok" {
    try expectExchange(
        "GET /health HTTP/1.1\r\nhost: test\r\nconnection: close\r\n\r\n",
        "HTTP/1.1 200 OK\r\nconnection: close\r\ncontent-length: 2\r\ncontent-type: text/plain\r\n\r\nok",
        1,
    );
}

test "GET /hello/<name> greets" {
    try expectExchange(
        "GET /hello/zig HTTP/1.1\r\nconnection: close\r\n\r\n",
        "HTTP/1.1 200 OK\r\nconnection: close\r\ncontent-length: 11\r\ncontent-type: text/plain\r\n\r\nHello, zig!",
        1,
    );
    try expectExchange(
        "GET /hello/Ada?lang=en HTTP/1.1\r\nconnection: close\r\n\r\n",
        "HTTP/1.1 200 OK\r\nconnection: close\r\ncontent-length: 11\r\ncontent-type: text/plain\r\n\r\nHello, Ada!",
        1,
    );
}

test "unknown paths answer 404" {
    const not_found = "HTTP/1.1 404 Not Found\r\nconnection: close\r\ncontent-length: 9\r\ncontent-type: text/plain\r\n\r\nnot found";
    try expectExchange("GET /missing HTTP/1.1\r\nconnection: close\r\n\r\n", not_found, 1);
    try expectExchange("GET /hello/ HTTP/1.1\r\nconnection: close\r\n\r\n", not_found, 1);
    try expectExchange("GET /healthz HTTP/1.1\r\nconnection: close\r\n\r\n", not_found, 1);
    try expectExchange("DELETE / HTTP/1.1\r\nconnection: close\r\n\r\n", not_found, 1);
}

test "known paths with the wrong method answer 405" {
    try expectExchange(
        "POST /health HTTP/1.1\r\nconnection: close\r\ncontent-length: 0\r\n\r\n",
        "HTTP/1.1 405 Method Not Allowed\r\nconnection: close\r\ncontent-length: 18\r\ncontent-type: text/plain\r\nallow: GET\r\n\r\nmethod not allowed",
        1,
    );
    try expectExchange(
        "PUT /hello/x HTTP/1.1\r\nconnection: close\r\n\r\n",
        "HTTP/1.1 405 Method Not Allowed\r\nconnection: close\r\ncontent-length: 18\r\ncontent-type: text/plain\r\nallow: GET\r\n\r\nmethod not allowed",
        1,
    );
    try expectExchange(
        "GET /echo HTTP/1.1\r\nconnection: close\r\n\r\n",
        "HTTP/1.1 405 Method Not Allowed\r\nconnection: close\r\ncontent-length: 18\r\ncontent-type: text/plain\r\nallow: POST\r\n\r\nmethod not allowed",
        1,
    );
}

test "POST /echo returns the body with its content type" {
    try expectExchange(
        "POST /echo HTTP/1.1\r\nconnection: close\r\ncontent-type: application/json\r\ncontent-length: 13\r\n\r\n{\"zig\": 0.17}",
        "HTTP/1.1 200 OK\r\nconnection: close\r\ncontent-length: 13\r\ncontent-type: application/json\r\n\r\n{\"zig\": 0.17}",
        1,
    );
    try expectExchange(
        "POST /echo HTTP/1.1\r\nconnection: close\r\ncontent-length: 3\r\n\r\nabc",
        "HTTP/1.1 200 OK\r\nconnection: close\r\ncontent-length: 3\r\ncontent-type: application/octet-stream\r\n\r\nabc",
        1,
    );
    try expectExchange(
        "POST /echo HTTP/1.1\r\nconnection: close\r\n\r\n",
        "HTTP/1.1 200 OK\r\nconnection: close\r\ncontent-length: 0\r\ncontent-type: application/octet-stream\r\n\r\n",
        1,
    );
}

test "POST /echo reads chunked bodies" {
    try expectExchange(
        "POST /echo HTTP/1.1\r\nconnection: close\r\ncontent-type: text/plain\r\ntransfer-encoding: chunked\r\n\r\n5\r\nhello\r\n6\r\n world\r\n0\r\n\r\n",
        "HTTP/1.1 200 OK\r\nconnection: close\r\ncontent-length: 11\r\ncontent-type: text/plain\r\n\r\nhello world",
        1,
    );
}

test "POST /echo rejects bodies over the limit and closes" {
    const body = try gpa.alloc(u8, solution.max_body_len + 1);
    defer gpa.free(body);
    @memset(body, 'b');
    // The client wants to keep the connection, but the unread body forces the server to close it.
    const request = try std.fmt.allocPrint(gpa, "POST /echo HTTP/1.1\r\ncontent-length: {d}\r\n\r\n{s}", .{ body.len, body });
    defer gpa.free(request);
    try expectExchange(
        request,
        "HTTP/1.1 413 Payload Too Large\r\nconnection: close\r\ncontent-length: 17\r\ncontent-type: text/plain\r\n\r\npayload too large",
        1,
    );

    const exact = try std.fmt.allocPrint(gpa, "POST /echo HTTP/1.1\r\nconnection: close\r\ncontent-length: {d}\r\n\r\n{s}", .{ body.len - 1, body[1..] });
    defer gpa.free(exact);
    var server: TestServer = undefined;
    try server.start();
    const response = try exchange(server.port(), exact);
    defer gpa.free(response);
    try std.testing.expectEqual(@as(u32, 1), try server.finish());
    try std.testing.expect(std.mem.startsWith(u8, response, "HTTP/1.1 200 OK\r\n"));
    try std.testing.expect(std.mem.endsWith(u8, response, body[1..]));
}

test "a connection serves requests until the client closes it" {
    try expectExchange(
        "GET /health HTTP/1.1\r\n\r\n" ++
            "POST /echo HTTP/1.1\r\ncontent-length: 2\r\n\r\nhi" ++
            "GET /nope HTTP/1.1\r\nconnection: close\r\n\r\n" ++
            "GET /health HTTP/1.1\r\n\r\n",
        "HTTP/1.1 200 OK\r\ncontent-length: 2\r\ncontent-type: text/plain\r\n\r\nok" ++
            "HTTP/1.1 200 OK\r\ncontent-length: 2\r\ncontent-type: application/octet-stream\r\n\r\nhi" ++
            "HTTP/1.1 404 Not Found\r\nconnection: close\r\ncontent-length: 9\r\ncontent-type: text/plain\r\n\r\nnot found",
        3,
    );
}

test "HTTP/1.0 requests close the connection" {
    try expectExchange(
        "GET /health HTTP/1.0\r\n\r\nGET /health HTTP/1.0\r\n\r\n",
        "HTTP/1.1 200 OK\r\nconnection: close\r\ncontent-length: 2\r\ncontent-type: text/plain\r\n\r\nok",
        1,
    );
}

test "malformed requests answer 400 and close" {
    const bad_request = "HTTP/1.1 400 Bad Request\r\nconnection: close\r\ncontent-length: 0\r\n\r\n";
    try expectExchange("BREW /pot HTTP/1.1\r\n\r\n", bad_request, 0);
    try expectExchange("GET /health HTTP/9.9\r\n\r\n", bad_request, 0);
    try expectExchange("GET /health HTTP/1.1\r\n\r\nnonsense\r\n\r\n", "HTTP/1.1 200 OK\r\ncontent-length: 2\r\ncontent-type: text/plain\r\n\r\nok" ++ bad_request, 1);
}

test "a client that disconnects without a request is not an error" {
    var server: TestServer = undefined;
    try server.start();
    const address: net.IpAddress = .{ .ip4 = .loopback(server.port()) };
    const stream = try address.connect(io, .{ .mode = .stream });
    stream.close(io);
    try std.testing.expectEqual(@as(u32, 0), try server.finish());
}

test "a truncated request head is an error" {
    var server: TestServer = undefined;
    try server.start();
    const address: net.IpAddress = .{ .ip4 = .loopback(server.port()) };
    const stream = try address.connect(io, .{ .mode = .stream });
    var write_buffer: [64]u8 = undefined;
    var writer = stream.writer(io, &write_buffer);
    try writer.interface.writeAll("GET /health HTT");
    try writer.interface.flush();
    stream.close(io);
    try std.testing.expectError(error.HttpRequestTruncated, server.finish());
}

test "std.http.Client talks to the server over one connection" {
    var server: TestServer = undefined;
    try server.start();
    {
        var client: std.http.Client = .{ .allocator = gpa, .io = io };
        defer client.deinit();
        var body: std.Io.Writer.Allocating = .init(gpa);
        defer body.deinit();
        var url_buffer: [64]u8 = undefined;

        const hello_url = try std.fmt.bufPrint(&url_buffer, "http://127.0.0.1:{d}/hello/client", .{server.port()});
        const hello = try client.fetch(.{ .location = .{ .url = hello_url }, .response_writer = &body.writer });
        try std.testing.expectEqual(std.http.Status.ok, hello.status);
        try std.testing.expectEqualStrings("Hello, client!", body.written());

        body.clearRetainingCapacity();
        const echo_url = try std.fmt.bufPrint(&url_buffer, "http://127.0.0.1:{d}/echo", .{server.port()});
        const echo = try client.fetch(.{ .location = .{ .url = echo_url }, .payload = "posted", .response_writer = &body.writer });
        try std.testing.expectEqual(std.http.Status.ok, echo.status);
        try std.testing.expectEqualStrings("posted", body.written());

        body.clearRetainingCapacity();
        const missing_url = try std.fmt.bufPrint(&url_buffer, "http://127.0.0.1:{d}/missing", .{server.port()});
        const missing = try client.fetch(.{ .location = .{ .url = missing_url }, .response_writer = &body.writer });
        try std.testing.expectEqual(std.http.Status.not_found, missing.status);
    }
    // Closing the client closes its pooled connection, which ends the served connection.
    try std.testing.expectEqual(@as(u32, 3), try server.finish());
}
