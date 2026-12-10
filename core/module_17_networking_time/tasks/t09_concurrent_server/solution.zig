const std = @import("std");
const Io = std.Io;
const net = std.Io.net;

pub const ReadLineError = error{ Timeout, ReadFailed, StreamTooLong } || Io.ConcurrentError || Io.Cancelable;

/// Reads the next line without its `\n`, or `null` at the end of the stream, waiting at most `timeout`.
pub fn readLineTimeout(io: Io, reader: *Io.Reader, timeout: Io.Duration) ReadLineError!?[]u8 {
    _ = io;
    _ = reader;
    _ = timeout;
    @panic("TODO");
}

/// Counters shared by all connection tasks.
pub const Stats = struct {
    accepted: std.atomic.Value(u64) = .init(0),
    active: std.atomic.Value(u64) = .init(0),
    completed: std.atomic.Value(u64) = .init(0),
    timed_out: std.atomic.Value(u64) = .init(0),
    rejected: std.atomic.Value(u64) = .init(0),
    lines: std.atomic.Value(u64) = .init(0),
};

/// A loopback server that numbers the lines of many concurrent clients.
pub const LineServer = struct {
    listener: net.Server,
    idle_timeout: Io.Duration,
    stats: Stats = .{},

    /// Listens on `127.0.0.1` with a port chosen by the operating system.
    pub fn listen(io: Io, idle_timeout: Io.Duration) net.IpAddress.ListenError!LineServer {
        _ = io;
        _ = idle_timeout;
        @panic("TODO");
    }

    /// Returns the port the server listens on.
    pub fn port(self: *const LineServer) u16 {
        _ = self;
        @panic("TODO");
    }

    /// Stops listening.
    pub fn deinit(self: *LineServer, io: Io) void {
        _ = self;
        _ = io;
        @panic("TODO");
    }

    /// Accepts connections and serves each on its own task until canceled or accepting fails.
    pub fn run(self: *LineServer, io: Io) net.Server.AcceptError!void {
        _ = self;
        _ = io;
        @panic("TODO");
    }

    /// Answers each line of one client with `<n>: <line>` until the client leaves, idles or the server shuts down.
    pub fn serveConnection(self: *LineServer, io: Io, stream: net.Stream) void {
        _ = self;
        _ = io;
        _ = stream;
        @panic("TODO");
    }
};
