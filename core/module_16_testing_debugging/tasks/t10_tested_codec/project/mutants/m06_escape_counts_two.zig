//! Mutant: encodedLen counts two bytes instead of three for every escaped byte.

const std = @import("std");
const real = @import("real");

pub const isUnreserved = real.isUnreserved;
pub const encode = real.encode;
pub const decode = real.decode;

pub fn encodedLen(input: []const u8) usize {
    var escaped: usize = 0;
    for (input) |c| escaped += @intFromBool(!real.isUnreserved(c));
    return real.encodedLen(input) - escaped;
}
