const std = @import("std");
const Io = std.Io;

/// The largest number of chunks `sumChunks` accepts.
pub const max_chunks = 16;

/// Returns the sum of `values`.
pub fn sum(values: []const u64) u64 {
    _ = values;
    @panic("TODO");
}

/// Sums `a` asynchronously while summing `b` on the calling task, and returns both sums added.
pub fn sumBoth(io: Io, a: []const u64, b: []const u64) u64 {
    _ = io;
    _ = a;
    _ = b;
    @panic("TODO");
}

/// Sums every chunk asynchronously and returns the total.
pub fn sumChunks(io: Io, chunks: []const []const u64) error{TooManyChunks}!u64 {
    _ = io;
    _ = chunks;
    @panic("TODO");
}

pub const HandOffError = Io.ConcurrentError || Io.Cancelable;

/// Receives `1...count` from a concurrent producer through a one-element queue and returns their sum.
pub fn handOff(io: Io, count: u32) HandOffError!u64 {
    _ = io;
    _ = count;
    @panic("TODO");
}
