//! Mutant: decode stops at the first decoded zero byte, like a C string.

const std = @import("std");
const real = @import("real");

pub const isUnreserved = real.isUnreserved;
pub const encodedLen = real.encodedLen;
pub const encode = real.encode;

pub fn decode(input: []const u8, out: []u8) error{InvalidEscape}![]u8 {
    const decoded = try real.decode(input, out);
    return decoded[0 .. std.mem.findScalar(u8, decoded, 0) orelse decoded.len];
}
