const std = @import("std");
const Io = std.Io;

/// How a backoff delay is randomized.
pub const Jitter = enum { none, full, equal };

/// Exponential backoff: `base * 2^attempt`, limited to `cap`, then randomized by `jitter`.
pub const Backoff = struct {
    base: Io.Duration,
    cap: Io.Duration,
    jitter: Jitter = .full,

    /// Returns the delay before retry number `attempt`, counting from 0.
    pub fn delay(self: Backoff, r: std.Random, attempt: u32) Io.Duration {
        _ = self;
        _ = r;
        _ = attempt;
        @panic("TODO");
    }
};

/// A service that fails a number of times before it answers.
pub const Flaky = struct {
    failures_left: u32,
    value: u32,
    calls: u32 = 0,

    /// Counts the call, then fails while `failures_left > 0` (decrementing it), otherwise returns `value`.
    pub fn call(self: *Flaky) error{Unavailable}!u32 {
        _ = self;
        @panic("TODO");
    }
};

/// Calls `flaky` up to `delays.len + 1` times, sleeping a backoff delay before each retry.
pub fn retry(io: Io, r: std.Random, backoff: Backoff, flaky: *Flaky, delays: []Io.Duration) (error{Unavailable} || Io.Cancelable)!u32 {
    _ = io;
    _ = r;
    _ = backoff;
    _ = flaky;
    _ = delays;
    @panic("TODO");
}

/// Keeps a uniform random sample of a stream of items (Algorithm R).
pub const Reservoir = struct {
    slots: []u32,
    seen: u64 = 0,

    /// Returns an empty reservoir that keeps up to `slots.len` items.
    pub fn init(slots: []u32) Reservoir {
        _ = slots;
        @panic("TODO");
    }

    /// Offers the next item of the stream to the sample.
    pub fn add(self: *Reservoir, r: std.Random, item: u32) void {
        _ = self;
        _ = r;
        _ = item;
        @panic("TODO");
    }

    /// Returns the sampled items.
    pub fn sample(self: *const Reservoir) []const u32 {
        _ = self;
        @panic("TODO");
    }
};

/// A rate limiter that earns one token per `interval`, up to `capacity`, with time passed in.
pub const TokenBucket = struct {
    capacity: u32,
    interval: Io.Duration,
    tokens: u32,
    last: Io.Timestamp,

    /// Returns a full bucket whose tokens are credited up to `now`.
    pub fn init(capacity: u32, interval: Io.Duration, now: Io.Timestamp) TokenBucket {
        _ = capacity;
        _ = interval;
        _ = now;
        @panic("TODO");
    }

    /// Credits the tokens earned between `last` and `now`.
    pub fn refill(self: *TokenBucket, now: Io.Timestamp) void {
        _ = self;
        _ = now;
        @panic("TODO");
    }

    /// Takes `n` tokens if they are available at `now`.
    pub fn tryTake(self: *TokenBucket, now: Io.Timestamp, n: u32) bool {
        _ = self;
        _ = now;
        _ = n;
        @panic("TODO");
    }

    /// Returns how long after `now` `n` tokens will be available, or `null` when `n > capacity`.
    pub fn waitTime(self: *TokenBucket, now: Io.Timestamp, n: u32) ?Io.Duration {
        _ = self;
        _ = now;
        _ = n;
        @panic("TODO");
    }

    /// Takes `n` tokens, sleeping on the awake clock until they are available.
    pub fn take(self: *TokenBucket, io: Io, n: u32) (error{TooMany} || Io.Cancelable)!void {
        _ = self;
        _ = io;
        _ = n;
        @panic("TODO");
    }
};
