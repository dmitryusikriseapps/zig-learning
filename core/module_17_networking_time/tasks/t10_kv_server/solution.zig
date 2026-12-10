const std = @import("std");
const Io = std.Io;
const net = std.Io.net;
const Allocator = std.mem.Allocator;

/// The longest key the store accepts.
pub const max_key_len = 64;
/// The longest value the store accepts.
pub const max_value_len = 256;

/// A thread-safe key-value store whose entries may expire.
pub const Store = struct {
    gpa: Allocator,
    mutex: Io.Mutex = .init,
    map: std.StringHashMapUnmanaged(Entry) = .empty,
    hits: u64 = 0,
    misses: u64 = 0,
    expired: u64 = 0,

    /// One stored value and the moment it expires, if it does.
    pub const Entry = struct {
        value: []u8,
        expires: ?Io.Timestamp,
    };

    /// Point-in-time counters of a store.
    pub const Stats = struct {
        keys: usize,
        hits: u64,
        misses: u64,
        expired: u64,
    };

    /// Creates an empty store that allocates keys and values with `gpa`.
    pub fn init(gpa: Allocator) Store {
        _ = gpa;
        @panic("TODO");
    }

    /// Frees every key and value.
    pub fn deinit(self: *Store) void {
        _ = self;
        @panic("TODO");
    }

    pub const SetError = error{ KeyTooLong, ValueTooLong } || Allocator.Error || Io.Cancelable;

    /// Stores a copy of `value` under a copy of `key`, expiring `ttl` after `now` if `ttl` is given.
    pub fn set(self: *Store, io: Io, key: []const u8, value: []const u8, now: Io.Timestamp, ttl: ?Io.Duration) SetError!void {
        _ = self;
        _ = io;
        _ = key;
        _ = value;
        _ = now;
        _ = ttl;
        @panic("TODO");
    }

    /// Copies the live value of `key` into `buffer` and returns it, or returns null.
    pub fn get(self: *Store, io: Io, key: []const u8, now: Io.Timestamp, buffer: *[max_value_len]u8) Io.Cancelable!?[]u8 {
        _ = self;
        _ = io;
        _ = key;
        _ = now;
        _ = buffer;
        @panic("TODO");
    }

    /// Removes `key` and returns whether a live entry was removed.
    pub fn del(self: *Store, io: Io, key: []const u8, now: Io.Timestamp) Io.Cancelable!bool {
        _ = self;
        _ = io;
        _ = key;
        _ = now;
        @panic("TODO");
    }

    /// Removes every expired entry and returns the counters.
    pub fn stats(self: *Store, io: Io, now: Io.Timestamp) Io.Cancelable!Stats {
        _ = self;
        _ = io;
        _ = now;
        @panic("TODO");
    }
};

/// What the connection does after a command.
pub const Action = enum { keep_open, close };

pub const ExecuteError = Allocator.Error || Io.Writer.Error || Io.Cancelable;

/// Runs one command line against `store` and writes the response line to `out`, without flushing.
pub fn execute(store: *Store, io: Io, line: []const u8, now: Io.Timestamp, out: *Io.Writer) ExecuteError!Action {
    _ = store;
    _ = io;
    _ = line;
    _ = now;
    _ = out;
    @panic("TODO");
}

pub const ReadLineError = error{ Timeout, ReadFailed, StreamTooLong } || Io.ConcurrentError || Io.Cancelable;

/// Reads the next line without its `\n`, or `null` at the end of the stream, waiting at most `timeout`.
pub fn readLineTimeout(io: Io, reader: *Io.Reader, timeout: Io.Duration) ReadLineError!?[]u8 {
    _ = io;
    _ = reader;
    _ = timeout;
    @panic("TODO");
}

/// A loopback key-value server.
pub const Server = struct {
    listener: net.Server,
    store: *Store,
    idle_timeout: Io.Duration,
    accepted: std.atomic.Value(u64) = .init(0),
    active: std.atomic.Value(u64) = .init(0),
    timed_out: std.atomic.Value(u64) = .init(0),

    /// Listens on `127.0.0.1:listen_port`; port 0 lets the operating system choose.
    pub fn listen(io: Io, listen_port: u16, store: *Store, idle_timeout: Io.Duration) net.IpAddress.ListenError!Server {
        _ = io;
        _ = listen_port;
        _ = store;
        _ = idle_timeout;
        @panic("TODO");
    }

    /// Returns the port the server listens on.
    pub fn port(self: *const Server) u16 {
        _ = self;
        @panic("TODO");
    }

    /// Stops listening.
    pub fn deinit(self: *Server, io: Io) void {
        _ = self;
        _ = io;
        @panic("TODO");
    }

    /// Accepts and serves connections concurrently until canceled or accepting fails.
    pub fn run(self: *Server, io: Io) net.Server.AcceptError!void {
        _ = self;
        _ = io;
        @panic("TODO");
    }

    /// Executes the command lines of one client until it quits, idles, fails or the server shuts down.
    pub fn serveConnection(self: *Server, io: Io, stream: net.Stream) void {
        _ = self;
        _ = io;
        _ = stream;
        @panic("TODO");
    }
};

/// How a client retries connecting.
pub const RetryPolicy = struct {
    attempts: u32,
    base: Io.Duration,
    cap: Io.Duration,

    /// Returns the sleep before retry number `retry` (1 for the first retry), with full jitter.
    pub fn delay(self: RetryPolicy, r: std.Random, retry: u32) Io.Duration {
        _ = self;
        _ = r;
        _ = retry;
        @panic("TODO");
    }
};

/// Connects to `127.0.0.1:port`, retrying refused connections with jittered exponential backoff.
pub fn connectWithRetry(io: Io, port: u16, policy: RetryPolicy, r: std.Random) net.IpAddress.ConnectError!net.Stream {
    _ = io;
    _ = port;
    _ = policy;
    _ = r;
    @panic("TODO");
}

/// A connected client; it must not move after `connect`.
pub const Client = struct {
    stream: net.Stream,
    read_buffer: [1024]u8,
    write_buffer: [1024]u8,
    reader: net.Stream.Reader,
    writer: net.Stream.Writer,

    /// Connects with `connectWithRetry` and sets up buffered reading and writing.
    pub fn connect(self: *Client, io: Io, port: u16, policy: RetryPolicy, r: std.Random) net.IpAddress.ConnectError!void {
        _ = self;
        _ = io;
        _ = port;
        _ = policy;
        _ = r;
        @panic("TODO");
    }

    /// Closes the connection.
    pub fn close(self: *Client, io: Io) void {
        _ = self;
        _ = io;
        @panic("TODO");
    }

    pub const CallError = error{ ReadFailed, WriteFailed, StreamTooLong, ConnectionClosed };

    /// Sends one command line and returns the response line without its `\n`, valid until the next call.
    pub fn call(self: *Client, command: []const u8) CallError![]u8 {
        _ = self;
        _ = command;
        @panic("TODO");
    }
};
