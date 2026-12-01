const std = @import("std");
const Io = std.Io;

/// One number to parse and the slot for its result.
pub const Job = struct {
    text: []const u8,
    value: ?u32 = null,
    err: ?std.fmt.ParseIntError = null,
};

/// Parses `job.text` into `job.value`, or stores the error in `job.err`.
pub fn parseJob(job: *Job) void {
    _ = job;
    @panic("TODO");
}

pub const ParseAllError = Io.Cancelable || std.fmt.ParseIntError;

/// Parses every job in one group and returns the sum, or the error of the first failed job.
pub fn parseAll(io: Io, jobs: []Job) ParseAllError!u64 {
    _ = io;
    _ = jobs;
    @panic("TODO");
}

/// How many workers had passed the gate before and after it was opened.
pub const GateResult = struct {
    before: u32,
    after: u32,
};

pub const GateError = Io.ConcurrentError || Io.Cancelable;

/// Starts `worker_count` workers that wait at a gate, opens it, and reports how many passed.
pub fn openGate(io: Io, worker_count: u32) GateError!GateResult {
    _ = io;
    _ = worker_count;
    @panic("TODO");
}
