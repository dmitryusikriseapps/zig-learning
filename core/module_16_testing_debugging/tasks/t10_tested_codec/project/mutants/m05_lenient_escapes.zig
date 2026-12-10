//! Mutant: decode copies the input as it is when it contains an invalid escape.

const std = @import("std");
const real = @import("real");

pub const isUnreserved = real.isUnreserved;
pub const encodedLen = real.encodedLen;
pub const encode = real.encode;

pub fn decode(input: []const u8, out: []u8) error{InvalidEscape}![]u8 {
    return real.decode(input, out) catch {
        @memcpy(out[0..input.len], input);
        return out[0..input.len];
    };
}
