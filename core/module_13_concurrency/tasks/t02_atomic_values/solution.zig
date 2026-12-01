const std = @import("std");

/// The values of a `Stats` at one moment.
pub const Snapshot = struct {
    count: u64,
    total: u64,
    min: ?u64,
    max: ?u64,
};

/// Sample statistics that any number of threads can update at once.
pub const Stats = struct {
    count: std.atomic.Value(u64) = .init(0),
    total: std.atomic.Value(u64) = .init(0),
    min: std.atomic.Value(u64) = .init(std.math.maxInt(u64)),
    max: std.atomic.Value(u64) = .init(0),

    /// Adds `sample` to the statistics.
    pub fn record(self: *Stats, sample: u64) void {
        _ = self;
        _ = sample;
        @panic("TODO");
    }

    /// Returns the current values; `min` and `max` are `null` without samples.
    pub fn snapshot(self: *const Stats) Snapshot {
        _ = self;
        @panic("TODO");
    }

    /// Restores the initial values and returns the replaced ones.
    pub fn reset(self: *Stats) Snapshot {
        _ = self;
        @panic("TODO");
    }
};

pub const RecordError = error{InvalidThreadCount} || std.Thread.SpawnError;

/// Records every sample, spread over `thread_count` threads by index modulo `thread_count`.
pub fn recordParallel(stats: *Stats, samples: []const u64, thread_count: usize) RecordError!void {
    _ = stats;
    _ = samples;
    _ = thread_count;
    @panic("TODO");
}

/// A set of 64 slots that threads can claim at most once each.
pub const ClaimSet = struct {
    bits: std.atomic.Value(u64) = .init(0),

    /// Claims slot `index` and returns whether this call was the one that claimed it.
    pub fn claim(self: *ClaimSet, index: u6) bool {
        _ = self;
        _ = index;
        @panic("TODO");
    }

    /// Returns whether slot `index` is claimed.
    pub fn isClaimed(self: *const ClaimSet, index: u6) bool {
        _ = self;
        _ = index;
        @panic("TODO");
    }
};
