const std = @import("std");
const Io = std.Io;

/// Waits until every event in `events` is set, with one timeout shared by all waits.
pub fn waitAll(io: Io, events: []Io.Event, timeout: Io.Timeout) Io.Event.WaitTimeoutError!void {
    _ = io;
    _ = events;
    _ = timeout;
    @panic("TODO");
}

pub const WithTimeoutError = error{Timeout} || Io.ConcurrentError || Io.Cancelable;

/// Returns `work(io, input)` if it finishes within `timeout`, otherwise cancels it and returns `error.Timeout`.
pub fn withTimeout(io: Io, comptime work: fn (Io, u32) Io.Cancelable!u32, input: u32, timeout: Io.Duration) WithTimeoutError!u32 {
    _ = io;
    _ = work;
    _ = input;
    _ = timeout;
    @panic("TODO");
}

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

/// Calls `flaky` every `interval` until it answers or `timeout` has passed.
pub fn retryUntil(io: Io, flaky: *Flaky, interval: Io.Duration, timeout: Io.Duration) (error{Timeout} || Io.Cancelable)!u32 {
    _ = io;
    _ = flaky;
    _ = interval;
    _ = timeout;
    @panic("TODO");
}
