const std = @import("std");
const solution = @import("solution.zig");

const Smith = std.testing.Smith;
const DecodeError = solution.DecodeError;

const Run = struct { byte: u64, len: u64 };

/// Returns the bytes that make `generate` draw `runs` from a `Smith` in corpus mode:
/// an `eos` byte, then `value(u8)` and `valueRangeAtMost(u16, ...)` as little-endian `u64`s.
inline fn runsInput(comptime runs: []const Run) []const u8 {
    comptime {
        var bytes: []const u8 = &.{};
        for (runs) |run| {
            bytes = bytes ++ .{0} ++ std.mem.toBytes(std.mem.nativeToLittle(u64, run.byte)) ++
                std.mem.toBytes(std.mem.nativeToLittle(u64, run.len));
        }
        return bytes ++ .{1};
    }
}

fn encodeRuns(input: []const u8, out: []u8, max_run: usize) []u8 {
    var len: usize = 0;
    var i: usize = 0;
    while (i < input.len) {
        var run: usize = 1;
        while (i + run < input.len and input[i + run] == input[i] and run < max_run) run += 1;
        out[len] = @truncate(run);
        out[len + 1] = input[i];
        len += 2;
        i += run;
    }
    return out[0..len];
}

fn encodeCorrect(input: []const u8, out: []u8) []u8 {
    return encodeRuns(input, out, 255);
}

fn decodeCorrect(encoded: []const u8, out: []u8) DecodeError![]u8 {
    if (encoded.len % 2 != 0) return error.InvalidEncoding;
    var len: usize = 0;
    var i: usize = 0;
    while (i < encoded.len) : (i += 2) {
        const count = encoded[i];
        if (count == 0) return error.InvalidEncoding;
        if (out.len - len < count) return error.NoSpaceLeft;
        @memset(out[len..][0..count], encoded[i + 1]);
        len += count;
    }
    return out[0..len];
}

/// Counts wrap around: a run of 300 bytes becomes the count 44.
fn encodeWrapping(input: []const u8, out: []u8) []u8 {
    return encodeRuns(input, out, 1000);
}

/// Splits runs after 128 bytes instead of 255.
fn encodeShortRuns(input: []const u8, out: []u8) []u8 {
    return encodeRuns(input, out, 128);
}

/// Forgets the last run.
fn encodeDropsLast(input: []const u8, out: []u8) []u8 {
    const encoded = encodeCorrect(input, out);
    return encoded[0..encoded.len -| 2];
}

/// Rejects a pair that continues the run of the previous pair, which only canonical encodings avoid.
fn decodeStrict(encoded: []const u8, out: []u8) DecodeError![]u8 {
    var i: usize = 2;
    while (i + 1 < encoded.len) : (i += 2) {
        if (encoded[i + 1] == encoded[i - 1] and encoded[i - 2] != 255) return error.InvalidEncoding;
    }
    return decodeCorrect(encoded, out);
}

/// Writes one byte too few for the count 255.
fn decodeShort255(encoded: []const u8, out: []u8) DecodeError![]u8 {
    const decoded = try decodeCorrect(encoded, out);
    var missing: usize = 0;
    var i: usize = 0;
    while (i < encoded.len) : (i += 2) missing += @intFromBool(encoded[i] == 255);
    return decoded[0 .. decoded.len - missing];
}

/// Reuses the byte of the previous pair for runs of length 1.
fn decodeStaleByte(encoded: []const u8, out: []u8) DecodeError![]u8 {
    const decoded = try decodeCorrect(encoded, out);
    var previous: u8 = 0;
    var len: usize = 0;
    var i: usize = 0;
    while (i < encoded.len) : (i += 2) {
        if (encoded[i] == 1) decoded[len] = previous;
        previous = decoded[len];
        len += encoded[i];
    }
    return decoded;
}

const correct: solution.Codec = .{ .encode = encodeCorrect, .decode = decodeCorrect };
const wrapping: solution.Codec = .{ .encode = encodeWrapping, .decode = decodeCorrect };
const short_runs: solution.Codec = .{ .encode = encodeShortRuns, .decode = decodeCorrect };
const drops_last: solution.Codec = .{ .encode = encodeDropsLast, .decode = decodeCorrect };
const strict: solution.Codec = .{ .encode = encodeCorrect, .decode = decodeStrict };
const short_255: solution.Codec = .{ .encode = encodeCorrect, .decode = decodeShort255 };
const stale_byte: solution.Codec = .{ .encode = encodeCorrect, .decode = decodeStaleByte };

const single_corpus = [_][]const u8{
    runsInput(&.{ .{ .byte = 'a', .len = 3 }, .{ .byte = 'b', .len = 1 }, .{ .byte = 'a', .len = 2 } }),
    runsInput(&.{.{ .byte = 0, .len = 1 }}),
    runsInput(&.{.{ .byte = 'x', .len = 300 }}),
    runsInput(&.{ .{ .byte = 'y', .len = 255 }, .{ .byte = 'y', .len = 255 }, .{ .byte = 'z', .len = 2 } }),
    runsInput(&.{ .{ .byte = 'q', .len = 256 }, .{ .byte = 'r', .len = 600 }, .{ .byte = 's', .len = 600 } }),
    runsInput(&.{ .{ .byte = 1, .len = 1 }, .{ .byte = 2, .len = 1 }, .{ .byte = 3, .len = 1 }, .{ .byte = 255, .len = 7 } }),
};

const pair_corpus = [_][]const u8{
    runsInput(&.{.{ .byte = 'a', .len = 3 }}) ++ runsInput(&.{.{ .byte = 'b', .len = 2 }}),
    runsInput(&.{.{ .byte = 'a', .len = 255 }}) ++ runsInput(&.{.{ .byte = 'a', .len = 1 }}),
    runsInput(&.{ .{ .byte = 'c', .len = 1 }, .{ .byte = 'd', .len = 4 } }) ++ runsInput(&.{ .{ .byte = 'd', .len = 2 }, .{ .byte = 'c', .len = 1 } }),
    runsInput(&.{}) ++ runsInput(&.{.{ .byte = 'e', .len = 9 }}),
    runsInput(&.{.{ .byte = 'f', .len = 9 }}) ++ runsInput(&.{}),
};

test "generate draws runs until eos" {
    var buffer: [solution.max_input]u8 = undefined;
    var smith: Smith = .{ .in = runsInput(&.{ .{ .byte = 'a', .len = 3 }, .{ .byte = 'b', .len = 1 }, .{ .byte = 0, .len = 2 } }) };
    try std.testing.expectEqualSlices(u8, "aaab\x00\x00", solution.generate(&smith, &buffer));
    var long: Smith = .{ .in = runsInput(&.{ .{ .byte = 'x', .len = 600 }, .{ .byte = 'y', .len = 1 } }) };
    const input = solution.generate(&long, &buffer);
    try std.testing.expectEqual(@as(usize, 601), input.len);
    try std.testing.expect(std.mem.allEqual(u8, input[0..600], 'x'));
    try std.testing.expectEqual(@as(u8, 'y'), input[600]);
}

test "generate returns an empty input for an empty smith" {
    var buffer: [16]u8 = undefined;
    var smith: Smith = .{ .in = "" };
    try std.testing.expectEqual(@as(usize, 0), solution.generate(&smith, &buffer).len);
    var stop: Smith = .{ .in = runsInput(&.{}) };
    try std.testing.expectEqual(@as(usize, 0), solution.generate(&stop, &buffer).len);
}

test "generate draws run lengths from 1 to 600" {
    var buffer: [solution.max_input]u8 = undefined;
    var smith: Smith = .{ .in = runsInput(&.{ .{ .byte = 'a', .len = 0 }, .{ .byte = 'b', .len = 601 }, .{ .byte = 300, .len = 2 } }) };
    try std.testing.expectEqualSlices(u8, "ab\x00\x00", solution.generate(&smith, &buffer));
}

test "generate stops when the buffer is full" {
    var buffer: [5]u8 = undefined;
    var smith: Smith = .{ .in = runsInput(&.{ .{ .byte = 'a', .len = 3 }, .{ .byte = 'b', .len = 10 }, .{ .byte = 'c', .len = 1 } }) };
    try std.testing.expectEqualSlices(u8, "aaabb", solution.generate(&smith, &buffer));
    var rest: [solution.max_input]u8 = undefined;
    try std.testing.expectEqualSlices(u8, "c", solution.generate(&smith, &rest));
}

test "generate leaves the rest of the smith for the next call" {
    var first_buffer: [solution.max_input]u8 = undefined;
    var second_buffer: [solution.max_input]u8 = undefined;
    var smith: Smith = .{ .in = runsInput(&.{.{ .byte = 'a', .len = 2 }}) ++ runsInput(&.{.{ .byte = 'b', .len = 3 }}) };
    try std.testing.expectEqualSlices(u8, "aa", solution.generate(&smith, &first_buffer));
    try std.testing.expectEqualSlices(u8, "bbb", solution.generate(&smith, &second_buffer));
}

test "every property holds for the correct codec" {
    try std.testing.fuzz(correct, solution.roundTrip, .{ .corpus = &single_corpus });
    try std.testing.fuzz(correct, solution.canonical, .{ .corpus = &single_corpus });
    try std.testing.fuzz(correct, solution.concatenation, .{ .corpus = &pair_corpus });
}

test "roundTrip catches codecs that lose bytes" {
    try std.testing.expectError(error.RoundTripMismatch, std.testing.fuzz(wrapping, solution.roundTrip, .{ .corpus = &single_corpus }));
    try std.testing.expectError(error.RoundTripMismatch, std.testing.fuzz(drops_last, solution.roundTrip, .{ .corpus = &single_corpus }));
    try std.testing.expectError(error.RoundTripMismatch, std.testing.fuzz(short_255, solution.roundTrip, .{ .corpus = &single_corpus }));
}

test "roundTrip compares bytes, not only lengths" {
    try std.testing.expectError(error.RoundTripMismatch, std.testing.fuzz(stale_byte, solution.roundTrip, .{ .corpus = &single_corpus }));
}

test "roundTrip accepts codecs that only differ in their encoding" {
    try std.testing.fuzz(short_runs, solution.roundTrip, .{ .corpus = &single_corpus });
}

test "canonical catches runs that are split too early" {
    try std.testing.expectError(error.NotCanonical, std.testing.fuzz(short_runs, solution.canonical, .{ .corpus = &single_corpus }));
}

test "canonical catches zero counts" {
    const run_256 = [_][]const u8{runsInput(&.{.{ .byte = 'q', .len = 256 }})};
    try std.testing.expectError(error.NotCanonical, std.testing.fuzz(wrapping, solution.canonical, .{ .corpus = &run_256 }));
}

test "concatenation catches decoders that require canonical input" {
    try std.testing.fuzz(strict, solution.roundTrip, .{ .corpus = &single_corpus });
    try std.testing.fuzz(strict, solution.canonical, .{ .corpus = &single_corpus });
    try std.testing.expectError(error.ConcatenationMismatch, std.testing.fuzz(strict, solution.concatenation, .{ .corpus = &pair_corpus }));
}

test "properties check single inputs" {
    var smith: Smith = .{ .in = runsInput(&.{.{ .byte = 'x', .len = 300 }}) };
    try std.testing.expectError(error.RoundTripMismatch, solution.roundTrip(wrapping, &smith));
    var other: Smith = .{ .in = runsInput(&.{.{ .byte = 'x', .len = 100 }}) };
    try solution.roundTrip(wrapping, &other);
}
