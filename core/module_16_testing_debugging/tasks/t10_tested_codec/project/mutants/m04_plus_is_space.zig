//! Mutant: decode turns + into a space, like HTML form decoding.

const std = @import("std");
const real = @import("real");

pub const isUnreserved = real.isUnreserved;
pub const encodedLen = real.encodedLen;
pub const encode = real.encode;

pub fn decode(input: []const u8, out: []u8) error{InvalidEscape}![]u8 {
    const decoded = try real.decode(input, out);
    std.mem.replaceScalar(u8, decoded, '+', ' ');
    return decoded;
}
