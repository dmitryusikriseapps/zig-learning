const std = @import("std");
const Io = std.Io;

/// Measures total and per-lap time on one clock.
pub const Stopwatch = struct {
    clock: Io.Clock,
    started: Io.Timestamp,
    last_lap: Io.Timestamp,

    /// Returns a stopwatch started now on `clock`.
    pub fn start(io: Io, clock: Io.Clock) Stopwatch {
        _ = io;
        _ = clock;
        @panic("TODO");
    }

    /// Returns the time since `start`.
    pub fn elapsed(self: *const Stopwatch, io: Io) Io.Duration {
        _ = self;
        _ = io;
        @panic("TODO");
    }

    /// Returns the time since the previous lap, or since `start`, and begins a new lap.
    pub fn lap(self: *Stopwatch, io: Io) Io.Duration {
        _ = self;
        _ = io;
        @panic("TODO");
    }
};

/// Sleeps for `duration` on the awake clock and returns how long the sleep really took.
pub fn sleepMeasured(io: Io, duration: Io.Duration) Io.Cancelable!Io.Duration {
    _ = io;
    _ = duration;
    @panic("TODO");
}

/// Returns the resolution of `clock`, or `null` when the clock is unavailable or unsupported.
pub fn resolution(io: Io, clock: Io.Clock) ?Io.Duration {
    _ = io;
    _ = clock;
    @panic("TODO");
}

/// Returns the current Unix time in whole milliseconds.
pub fn unixMillis(io: Io) i64 {
    _ = io;
    @panic("TODO");
}

pub const ParseError = error{ InvalidDuration, Overflow };

/// Parses groups of `<digits><unit>` such as `1h30m` or `250ms` into a duration.
pub fn parseDuration(text: []const u8) ParseError!Io.Duration {
    _ = text;
    @panic("TODO");
}

/// Writes `d` as `[-]H:MM:SS.mmm`, truncating below milliseconds.
pub fn writeClock(w: *Io.Writer, d: Io.Duration) Io.Writer.Error!void {
    _ = w;
    _ = d;
    @panic("TODO");
}

/// Writes `<label>: n=<count> min=<min> avg=<avg> max=<max>` and a newline.
pub fn writeStats(w: *Io.Writer, label: []const u8, samples: []const Io.Duration) Io.Writer.Error!void {
    _ = w;
    _ = label;
    _ = samples;
    @panic("TODO");
}
