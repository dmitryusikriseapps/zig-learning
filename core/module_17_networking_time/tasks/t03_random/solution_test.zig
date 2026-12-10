const std = @import("std");
const solution = @import("solution.zig");

const io = std.testing.io;
const gpa = std.testing.allocator;

test "seededPrng seeds from io.random" {
    var a = solution.seededPrng(io);
    var b = solution.seededPrng(io);
    try std.testing.expect(a.random().int(u64) != b.random().int(u64));

    // `std.Io.failing` fills random buffers with zeros.
    var zero = solution.seededPrng(std.Io.failing);
    var expected: std.Random.DefaultPrng = .init(0);
    for (0..4) |_| try std.testing.expectEqual(expected.next(), zero.next());
}

test "sequence is reproducible from its seed" {
    var first: [64]u32 = undefined;
    var second: [64]u32 = undefined;
    solution.sequence(1234, 1000, &first);
    solution.sequence(1234, 1000, &second);
    try std.testing.expectEqualSlices(u32, &first, &second);
    for (first) |value| try std.testing.expect(value < 1000);

    var other: [64]u32 = undefined;
    solution.sequence(1235, 1000, &other);
    try std.testing.expect(!std.mem.eql(u32, &first, &other));
}

test "sequence draws without modulo bias" {
    for ([_]u64{ 0, 1, 42, std.math.maxInt(u64) }) |seed| {
        for ([_]u32{ 1, 6, 1000, 3_000_000_000 }) |bound| {
            var actual: [32]u32 = undefined;
            solution.sequence(seed, bound, &actual);
            var prng: std.Random.DefaultPrng = .init(seed);
            const r = prng.random();
            for (actual) |value| try std.testing.expectEqual(r.uintLessThan(u32, bound), value);
        }
    }
    solution.sequence(5, 10, &.{});
}

test "rollDice stays within range" {
    var prng: std.Random.DefaultPrng = .init(7);
    const r = prng.random();
    for (0..2000) |_| {
        const one = solution.rollDice(r, 1, 6);
        try std.testing.expect(one >= 1 and one <= 6);
        const three = solution.rollDice(r, 3, 6);
        try std.testing.expect(three >= 3 and three <= 18);
    }
    try std.testing.expectEqual(@as(u64, 0), solution.rollDice(r, 0, 6));
    try std.testing.expectEqual(@as(u64, 10), solution.rollDice(r, 10, 1));
    const big = solution.rollDice(r, 4, std.math.maxInt(u32));
    try std.testing.expect(big >= 4);
}

test "rollDice gives every face about equally often" {
    var prng: std.Random.DefaultPrng = .init(99);
    const r = prng.random();
    var counts: [7]u32 = @splat(0);
    for (0..60_000) |_| counts[@intCast(solution.rollDice(r, 1, 6))] += 1;
    try std.testing.expectEqual(@as(u32, 0), counts[0]);
    for (counts[1..]) |count| try std.testing.expect(count > 9_000 and count < 11_000);
}

test "uniform returns floats in range" {
    var prng: std.Random.DefaultPrng = .init(3);
    const r = prng.random();
    var sum: f64 = 0;
    for (0..20_000) |_| {
        const x = solution.uniform(r, -2.0, 6.0);
        try std.testing.expect(x >= -2.0 and x < 6.0);
        sum += x;
    }
    try std.testing.expectApproxEqAbs(@as(f64, 2.0), sum / 20_000, 0.1);
    try std.testing.expectEqual(@as(f64, 5.0), solution.uniform(r, 5.0, 5.0));
}

test "pickWeighted follows the weights" {
    var prng: std.Random.DefaultPrng = .init(11);
    const r = prng.random();
    const weights = [_]u32{ 1, 0, 3, 6 };
    var counts: [4]u32 = @splat(0);
    for (0..50_000) |_| counts[solution.pickWeighted(r, &weights).?] += 1;
    try std.testing.expectEqual(@as(u32, 0), counts[1]);
    try std.testing.expect(counts[0] > 4_500 and counts[0] < 5_500);
    try std.testing.expect(counts[2] > 14_000 and counts[2] < 16_000);
    try std.testing.expect(counts[3] > 29_000 and counts[3] < 31_000);
}

test "pickWeighted handles edge cases" {
    var prng: std.Random.DefaultPrng = .init(12);
    const r = prng.random();
    try std.testing.expectEqual(@as(?usize, null), solution.pickWeighted(r, &.{}));
    try std.testing.expectEqual(@as(?usize, null), solution.pickWeighted(r, &.{ 0, 0, 0 }));
    for (0..100) |_| {
        try std.testing.expectEqual(@as(?usize, 2), solution.pickWeighted(r, &.{ 0, 0, 5, 0 }));
        try std.testing.expectEqual(@as(?usize, 0), solution.pickWeighted(r, &.{1}));
    }
    const max = std.math.maxInt(u32);
    var counts: [3]u32 = @splat(0);
    for (0..3_000) |_| counts[solution.pickWeighted(r, &.{ max, max, max }).?] += 1;
    for (counts) |count| try std.testing.expect(count > 800 and count < 1_200);
}

test "permutation returns every index once" {
    var prng: std.Random.DefaultPrng = .init(5);
    const values = try solution.permutation(prng.random(), gpa, 50);
    defer gpa.free(values);
    var seen: [50]bool = @splat(false);
    for (values) |value| {
        try std.testing.expect(!seen[value]);
        seen[value] = true;
    }
    var in_order = true;
    for (values, 0..) |value, i| in_order = in_order and value == i;
    try std.testing.expect(!in_order);

    const empty = try solution.permutation(prng.random(), gpa, 0);
    defer gpa.free(empty);
    try std.testing.expectEqual(@as(usize, 0), empty.len);
}

test "permutation shuffles with the given generator" {
    var prng: std.Random.DefaultPrng = .init(77);
    const values = try solution.permutation(prng.random(), gpa, 20);
    defer gpa.free(values);
    var expected: [20]u32 = undefined;
    for (&expected, 0..) |*value, i| value.* = @intCast(i);
    var again: std.Random.DefaultPrng = .init(77);
    again.random().shuffle(u32, &expected);
    try std.testing.expectEqualSlices(u32, &expected, values);
}

test "permutation reports allocation failure" {
    var prng: std.Random.DefaultPrng = .init(1);
    try std.testing.expectError(error.OutOfMemory, solution.permutation(prng.random(), std.testing.failing_allocator, 3));
}

test "secureToken returns lowercase hex" {
    const a = try solution.secureToken(io, 16);
    const b = try solution.secureToken(io, 16);
    try std.testing.expectEqual(@as(usize, 32), a.len);
    try std.testing.expect(!std.mem.eql(u8, &a, &b));
    for (a) |c| try std.testing.expect(std.ascii.isDigit(c) or (c >= 'a' and c <= 'f'));
    const empty = try solution.secureToken(io, 0);
    try std.testing.expectEqual(@as(usize, 0), empty.len);
}

test "secureToken fails without an entropy source" {
    try std.testing.expectError(error.EntropyUnavailable, solution.secureToken(std.Io.failing, 8));
}
