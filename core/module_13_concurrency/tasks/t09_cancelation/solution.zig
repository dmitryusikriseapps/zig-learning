const std = @import("std");
const Io = std.Io;

/// Returns `value` once `signal` is set; counts in `canceled` when the wait is canceled.
pub fn waitForSignal(io: Io, signal: *Io.Event, value: u32, canceled: *std.atomic.Value(u32)) Io.Cancelable!u32 {
    _ = io;
    _ = signal;
    _ = value;
    _ = canceled;
    @panic("TODO");
}

/// The result of a canceled task and the number of cleanups it ran.
pub const CancelReport = struct {
    result: Io.Cancelable!u32,
    cleanups: u32,
};

/// Cancels a task that waits for a signal that never comes.
pub fn cancelWaiter(io: Io) Io.ConcurrentError!CancelReport {
    _ = io;
    @panic("TODO");
}

/// Sets `done` and returns `value`.
pub fn finish(io: Io, done: *Io.Event, value: u32) Io.Cancelable!u32 {
    _ = io;
    _ = done;
    _ = value;
    @panic("TODO");
}

/// Cancels a task after it has finished its work and returns its result.
pub fn cancelFinished(io: Io, value: u32) (Io.ConcurrentError || Io.Cancelable)!u32 {
    _ = io;
    _ = value;
    @panic("TODO");
}

/// Returns the wrapping sum of `0..<limit`, checking for cancelation every 1024 steps.
pub fn crunch(io: Io, limit: u64, progress: *std.atomic.Value(u64)) Io.Cancelable!u64 {
    _ = io;
    _ = limit;
    _ = progress;
    @panic("TODO");
}

/// Cancels a group of waiting workers and returns how many of them observed the cancelation.
pub fn cancelGroup(io: Io, worker_count: u32) Io.ConcurrentError!u32 {
    _ = io;
    _ = worker_count;
    @panic("TODO");
}
