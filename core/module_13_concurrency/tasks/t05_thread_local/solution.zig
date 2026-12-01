const std = @import("std");
const builtin = @import("builtin");

/// Increments the calling thread's call counter and returns the new value.
pub fn countCall() u32 {
    @panic("TODO");
}

/// Returns the calling thread's call counter.
pub fn callCount() u32 {
    @panic("TODO");
}

/// Sets the calling thread's call counter to 0.
pub fn resetCalls() void {
    @panic("TODO");
}

pub const RunError = error{TooManyJobs} || std.Thread.SpawnError;

/// Runs one counting job per element of `calls` and stores each job's final count in `results`.
pub fn countOnThreads(calls: []const u32, results: []u32) RunError!void {
    _ = calls;
    _ = results;
    @panic("TODO");
}

/// Formats `value` in decimal into a per-thread buffer that is valid until the next call on the same thread.
pub fn formatScratch(value: u64) []const u8 {
    _ = value;
    @panic("TODO");
}

/// Returns how many workers to use for `requested`, which is 1 in single-threaded builds.
pub fn workerCount(requested: usize) usize {
    _ = requested;
    @panic("TODO");
}
