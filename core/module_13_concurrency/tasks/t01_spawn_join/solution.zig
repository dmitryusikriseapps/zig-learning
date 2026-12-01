const std = @import("std");

/// The largest supported number of threads.
pub const max_threads = 8;

pub const Error = error{InvalidThreadCount} || std.Thread.SpawnError;

/// A half-open index range `start..<end`.
pub const Chunk = struct {
    start: usize,
    end: usize,
};

/// Returns the part of `0..<len` that thread `index` of `thread_count` works on.
pub fn chunk(len: usize, thread_count: usize, index: usize) Chunk {
    _ = len;
    _ = thread_count;
    _ = index;
    @panic("TODO");
}

/// Sums `values` with `thread_count` threads that each sum one chunk.
pub fn parallelSum(values: []const u64, thread_count: usize) Error!u64 {
    _ = values;
    _ = thread_count;
    @panic("TODO");
}

/// Sets `out[j] = j * j` with `thread_count` threads that each fill one chunk.
pub fn parallelSquares(out: []u64, thread_count: usize) Error!void {
    _ = out;
    _ = thread_count;
    @panic("TODO");
}
