const std = @import("std");
const solution = @import("solution.zig");

const io = std.testing.io;
const gpa = std.testing.allocator;
const Io = std.Io;
const net = std.Io.net;

/// A reader that hands out its data one byte per read, like a slow network.
const Trickle = struct {
    data: []const u8,
    pos: usize = 0,
    /// Report a read failure instead of the end of the stream.
    fail_at_end: bool = false,
    interface: Io.Reader,

    fn init(data: []const u8, buffer: []u8) Trickle {
        return .{ .data = data, .interface = .{
            .vtable = &.{ .stream = stream },
            .buffer = buffer,
            .seek = 0,
            .end = 0,
        } };
    }

    fn stream(r: *Io.Reader, w: *Io.Writer, limit: Io.Limit) Io.Reader.StreamError!usize {
        const self: *Trickle = @alignCast(@fieldParentPtr("interface", r));
        if (self.pos == self.data.len) return if (self.fail_at_end) error.ReadFailed else error.EndOfStream;
        if (limit == .nothing) return 0;
        try w.writeByte(self.data[self.pos]);
        self.pos += 1;
        return 1;
    }
};

fn framesOf(payloads: []const []const u8) ![]u8 {
    var out: Io.Writer.Allocating = .init(gpa);
    errdefer out.deinit();
    for (payloads) |payload| {
        try out.writer.writeInt(u32, @intCast(payload.len), .big);
        try out.writer.writeAll(payload);
    }
    return out.toOwnedSlice();
}

fn upper(request: []const u8, response: []u8) []const u8 {
    return std.ascii.upperString(response, request);
}

fn sizeOf(request: []const u8, response: []u8) []const u8 {
    return std.fmt.bufPrint(response, "{d} bytes", .{request.len}) catch unreachable;
}

test "writeFrame writes a big-endian length prefix" {
    var out: Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    try solution.writeFrame(&out.writer, "hi");
    try solution.writeFrame(&out.writer, "");
    try std.testing.expectEqualSlices(u8, &.{ 0, 0, 0, 2, 'h', 'i', 0, 0, 0, 0 }, out.written());

    const big = try gpa.alloc(u8, 300);
    defer gpa.free(big);
    @memset(big, 'x');
    out.clearRetainingCapacity();
    try solution.writeFrame(&out.writer, big);
    try std.testing.expectEqualSlices(u8, &.{ 0, 0, 1, 44 }, out.written()[0..4]);
    try std.testing.expectEqual(@as(usize, 304), out.written().len);
}

test "writeFrame does not flush" {
    var sink: Io.Writer.Allocating = .init(gpa);
    defer sink.deinit();
    var buffer: [64]u8 = undefined;
    var indirect: std.testing.WriterIndirect = .init(&sink.writer, &buffer);
    try solution.writeFrame(&indirect.interface, "abc");
    try std.testing.expectEqual(@as(usize, 0), sink.written().len);
    try indirect.interface.flush();
    try std.testing.expectEqual(@as(usize, 7), sink.written().len);
}

test "writeFrame enforces the maximum frame size" {
    const payload = try gpa.alloc(u8, solution.max_frame_len + 1);
    defer gpa.free(payload);
    @memset(payload, 0);
    var out: Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    try std.testing.expectError(error.FrameTooLarge, solution.writeFrame(&out.writer, payload));
    try std.testing.expectEqual(@as(usize, 0), out.written().len);
    try solution.writeFrame(&out.writer, payload[0..solution.max_frame_len]);
    var tiny: [3]u8 = undefined;
    var full: Io.Writer = .fixed(&tiny);
    try std.testing.expectError(error.WriteFailed, solution.writeFrame(&full, "a"));
}

test "readFrame reads frames until a clean end of stream" {
    const bytes = try framesOf(&.{ "first", "", "third frame" });
    defer gpa.free(bytes);
    var r: Io.Reader = .fixed(bytes);
    var buffer: [32]u8 = undefined;
    try std.testing.expectEqualStrings("first", (try solution.readFrame(&r, &buffer)).?);
    try std.testing.expectEqualStrings("", (try solution.readFrame(&r, &buffer)).?);
    try std.testing.expectEqualStrings("third frame", (try solution.readFrame(&r, &buffer)).?);
    try std.testing.expectEqual(@as(?[]u8, null), try solution.readFrame(&r, &buffer));
    try std.testing.expectEqual(@as(?[]u8, null), try solution.readFrame(&r, &buffer));
}

test "readFrame copies the payload into the caller's buffer" {
    const bytes = try framesOf(&.{"payload"});
    defer gpa.free(bytes);
    var r: Io.Reader = .fixed(bytes);
    var buffer: [16]u8 = undefined;
    const payload = (try solution.readFrame(&r, &buffer)).?;
    try std.testing.expectEqual(@intFromPtr(&buffer), @intFromPtr(payload.ptr));
}

test "readFrame handles reads of one byte at a time" {
    const bytes = try framesOf(&.{ "slow", "network", "" });
    defer gpa.free(bytes);
    var reader_buffer: [4]u8 = undefined;
    var trickle: Trickle = .init(bytes, &reader_buffer);
    var buffer: [16]u8 = undefined;
    try std.testing.expectEqualStrings("slow", (try solution.readFrame(&trickle.interface, &buffer)).?);
    try std.testing.expectEqualStrings("network", (try solution.readFrame(&trickle.interface, &buffer)).?);
    try std.testing.expectEqualStrings("", (try solution.readFrame(&trickle.interface, &buffer)).?);
    try std.testing.expectEqual(@as(?[]u8, null), try solution.readFrame(&trickle.interface, &buffer));
}

test "readFrame reports a stream that ends inside a frame" {
    var buffer: [16]u8 = undefined;
    for ([_][]const u8{ &.{0}, &.{ 0, 0, 0 }, &.{ 0, 0, 0, 3 }, &.{ 0, 0, 0, 3, 'a', 'b' } }) |bytes| {
        var r: Io.Reader = .fixed(bytes);
        try std.testing.expectError(error.Truncated, solution.readFrame(&r, &buffer));
    }
}

test "readFrame rejects frames that are too large" {
    var buffer: [8]u8 = undefined;
    var r: Io.Reader = .fixed(&.{ 0, 0, 0, 9, 1, 2, 3, 4, 5, 6, 7, 8, 9 });
    try std.testing.expectError(error.FrameTooLarge, solution.readFrame(&r, &buffer));
    var exact: Io.Reader = .fixed(&.{ 0, 0, 0, 8, 1, 2, 3, 4, 5, 6, 7, 8 });
    try std.testing.expectEqual(@as(usize, 8), (try solution.readFrame(&exact, &buffer)).?.len);

    const large = try gpa.alloc(u8, solution.max_frame_len + 10);
    defer gpa.free(large);
    var over_max: Io.Reader = .fixed(&.{ 0, 0, 0x10, 0x01 });
    try std.testing.expectError(error.FrameTooLarge, solution.readFrame(&over_max, large));
    var huge: Io.Reader = .fixed(&.{ 0xff, 0xff, 0xff, 0xff });
    try std.testing.expectError(error.FrameTooLarge, solution.readFrame(&huge, large));
}

test "readFrame reports a failing reader" {
    var buffer: [8]u8 = undefined;
    for ([_][]const u8{ "", &.{ 0, 0 }, &.{ 0, 0, 0, 2, 'a' } }) |bytes| {
        var reader_buffer: [4]u8 = undefined;
        var broken: Trickle = .init(bytes, &reader_buffer);
        broken.fail_at_end = true;
        try std.testing.expectError(error.ReadFailed, solution.readFrame(&broken.interface, &buffer));
    }
}

test "call sends a request and reads the response" {
    const responses = try framesOf(&.{ "pong", "second" });
    defer gpa.free(responses);
    var r: Io.Reader = .fixed(responses);
    var sent: Io.Writer.Allocating = .init(gpa);
    defer sent.deinit();
    var write_buffer: [64]u8 = undefined;
    var w: std.testing.WriterIndirect = .init(&sent.writer, &write_buffer);
    var buffer: [16]u8 = undefined;
    try std.testing.expectEqualStrings("pong", try solution.call(&r, &w.interface, "ping", &buffer));
    // The request must be flushed before waiting for the response.
    try std.testing.expectEqualSlices(u8, &.{ 0, 0, 0, 4, 'p', 'i', 'n', 'g' }, sent.written());
    try std.testing.expectEqualStrings("second", try solution.call(&r, &w.interface, "", &buffer));
    try std.testing.expectError(error.ConnectionClosed, solution.call(&r, &w.interface, "more", &buffer));
}

test "serve answers every request in order" {
    const requests = try framesOf(&.{ "hello", "", "Frames!" });
    defer gpa.free(requests);
    var reader_buffer: [4]u8 = undefined;
    var trickle: Trickle = .init(requests, &reader_buffer);
    var out: Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    try std.testing.expectEqual(@as(u64, 3), try solution.serve(&trickle.interface, &out.writer, upper));
    const expected = try framesOf(&.{ "HELLO", "", "FRAMES!" });
    defer gpa.free(expected);
    try std.testing.expectEqualSlices(u8, expected, out.written());
}

test "serve flushes each response" {
    const requests = try framesOf(&.{ "a", "bc" });
    defer gpa.free(requests);
    var r: Io.Reader = .fixed(requests);
    var sink: Io.Writer.Allocating = .init(gpa);
    defer sink.deinit();
    var write_buffer: [256]u8 = undefined;
    var w: std.testing.WriterIndirect = .init(&sink.writer, &write_buffer);
    try std.testing.expectEqual(@as(u64, 2), try solution.serve(&r, &w.interface, sizeOf));
    const expected = try framesOf(&.{ "1 bytes", "2 bytes" });
    defer gpa.free(expected);
    try std.testing.expectEqualSlices(u8, expected, sink.written());
}

test "serve stops at a broken frame" {
    var r: Io.Reader = .fixed(&.{ 0, 0, 0, 1, 'a', 0, 0 });
    var out: Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    try std.testing.expectError(error.Truncated, solution.serve(&r, &out.writer, upper));
    const expected = try framesOf(&.{"A"});
    defer gpa.free(expected);
    try std.testing.expectEqualSlices(u8, expected, out.written());
    var empty: Io.Reader = .fixed("");
    try std.testing.expectEqual(@as(u64, 0), try solution.serve(&empty, &out.writer, upper));
}

/// Shuts `stream` down after five seconds, so that a missing flush or shutdown fails the test
/// instead of hanging it.
fn watchdog(stream: net.Stream) std.Io.Cancelable!void {
    try io.sleep(.fromSeconds(5), .awake);
    stream.shutdown(io, .both) catch {};
}

fn acceptAndServe(server: *net.Server) solution.ServeError!u64 {
    const stream = server.accept(io) catch return error.ReadFailed;
    return solution.serveStream(io, stream, upper);
}

test "serveStream runs request and response round trips over TCP" {
    const address: net.IpAddress = .{ .ip4 = .loopback(0) };
    var server = try address.listen(io, .{});
    defer server.deinit(io);
    var serving = try io.concurrent(acceptAndServe, .{&server});
    defer _ = serving.cancel(io) catch {};

    const stream = try server.socket.address.connect(io, .{ .mode = .stream });
    defer stream.close(io);
    var guard = try io.concurrent(watchdog, .{stream});
    defer guard.cancel(io) catch {};
    var read_buffer: [64]u8 = undefined;
    var write_buffer: [64]u8 = undefined;
    var reader = stream.reader(io, &read_buffer);
    var writer = stream.writer(io, &write_buffer);
    var buffer: [solution.max_frame_len]u8 = undefined;
    try std.testing.expectEqualStrings("PING", try solution.call(&reader.interface, &writer.interface, "ping", &buffer));
    try std.testing.expectEqualStrings("", try solution.call(&reader.interface, &writer.interface, "", &buffer));
    const big = try gpa.alloc(u8, solution.max_frame_len);
    defer gpa.free(big);
    @memset(big, 'q');
    const reply = try solution.call(&reader.interface, &writer.interface, big, &buffer);
    try std.testing.expectEqual(@as(usize, solution.max_frame_len), reply.len);
    try std.testing.expect(std.mem.allEqual(u8, reply, 'Q'));
    try stream.shutdown(io, .send);
    try std.testing.expectEqual(@as(u64, 3), try serving.await(io));
    // The server closed its side after the clean end of stream.
    try std.testing.expectEqual(@as(?[]u8, null), try solution.readFrame(&reader.interface, &buffer));
}
