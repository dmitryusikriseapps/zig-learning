const std = @import("std");
const Io = std.Io;
const Allocator = std.mem.Allocator;

/// How `run` sizes the pool and when it gives up.
pub const Options = struct {
    worker_count: usize,
    queue_capacity: usize,
    max_failures: u64,
};

/// The totals of a completed run.
pub const Report = struct {
    processed: u64,
    failed: u64,
    sum: u64,
};

pub const RunError = error{ InvalidOptions, TooManyFailures } || Allocator.Error || Io.ConcurrentError || Io.Cancelable;

/// Parses every input on a pool of concurrent workers fed through a bounded queue.
pub fn run(io: Io, gpa: Allocator, inputs: []const []const u8, options: Options) RunError!Report {
    _ = io;
    _ = gpa;
    _ = inputs;
    _ = options;
    @panic("TODO");
}
