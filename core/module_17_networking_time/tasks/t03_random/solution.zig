const std = @import("std");
const Io = std.Io;

/// Returns a `DefaultPrng` seeded with a `u64` read from `io.random`.
pub fn seededPrng(io: Io) std.Random.DefaultPrng {
    _ = io;
    @panic("TODO");
}

/// Fills `out` with values below `bound` from a `DefaultPrng` seeded with `seed`.
pub fn sequence(seed: u64, bound: u32, out: []u32) void {
    _ = seed;
    _ = bound;
    _ = out;
    @panic("TODO");
}

/// Returns the sum of `count` rolls of a die with faces `1` to `sides`.
pub fn rollDice(r: std.Random, count: u32, sides: u32) u64 {
    _ = r;
    _ = count;
    _ = sides;
    @panic("TODO");
}

/// Returns a float in `[min, max)`.
pub fn uniform(r: std.Random, min: f64, max: f64) f64 {
    _ = r;
    _ = min;
    _ = max;
    @panic("TODO");
}

/// Returns an index chosen with probability proportional to its weight, or `null` when all weights are zero.
pub fn pickWeighted(r: std.Random, weights: []const u32) ?usize {
    _ = r;
    _ = weights;
    @panic("TODO");
}

/// Returns `0..n` in random order, owned by the caller.
pub fn permutation(r: std.Random, gpa: std.mem.Allocator, n: usize) std.mem.Allocator.Error![]u32 {
    _ = r;
    _ = gpa;
    _ = n;
    @panic("TODO");
}

/// Returns `2 * len` lowercase hex digits of `len` bytes from `io.randomSecure`.
pub fn secureToken(io: Io, comptime len: usize) Io.RandomSecureError![2 * len]u8 {
    _ = io;
    @panic("TODO");
}
