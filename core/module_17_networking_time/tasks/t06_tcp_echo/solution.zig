const std = @import("std");
const Io = std.Io;
const net = std.Io.net;

pub const ServeError = net.Server.AcceptError || error{ ReadFailed, WriteFailed };

/// A TCP server on the loopback address that echoes every byte back.
pub const EchoServer = struct {
    server: net.Server,

    /// Listens on `127.0.0.1` with a port chosen by the operating system.
    pub fn listen(io: Io) net.IpAddress.ListenError!EchoServer {
        _ = io;
        @panic("TODO");
    }

    /// Returns the port the server listens on.
    pub fn port(self: *const EchoServer) u16 {
        _ = self;
        @panic("TODO");
    }

    /// Accepts one connection, echoes it until the client stops sending, closes it and returns the echoed byte count.
    pub fn serveOne(self: *EchoServer, io: Io) ServeError!u64 {
        _ = self;
        _ = io;
        @panic("TODO");
    }

    /// Stops listening.
    pub fn deinit(self: *EchoServer, io: Io) void {
        _ = self;
        _ = io;
        @panic("TODO");
    }
};

pub const ClientError = net.IpAddress.ConnectError || net.ShutdownError || error{ ReadFailed, WriteFailed, StreamTooLong };

/// Sends `message` to `127.0.0.1:port`, ends the sending side, and returns the reply read until end of stream.
pub fn echoClient(io: Io, port: u16, message: []const u8, buffer: []u8) ClientError![]u8 {
    _ = io;
    _ = port;
    _ = message;
    _ = buffer;
    @panic("TODO");
}

/// The reply of a round trip and the byte count the server reported.
pub const RoundTrip = struct {
    reply: []u8,
    served: u64,
};

pub const RoundTripError = net.IpAddress.ListenError || Io.ConcurrentError || ServeError || ClientError;

/// Runs an echo server for one connection concurrently with a client that sends `message`.
pub fn roundTrip(io: Io, message: []const u8, buffer: []u8) RoundTripError!RoundTrip {
    _ = io;
    _ = message;
    _ = buffer;
    @panic("TODO");
}
