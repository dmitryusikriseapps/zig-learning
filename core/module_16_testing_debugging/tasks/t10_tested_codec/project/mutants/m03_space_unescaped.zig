//! Mutant: encode leaves spaces as they are.

const std = @import("std");
const real = @import("real");

pub const isUnreserved = real.isUnreserved;
pub const encodedLen = real.encodedLen;
pub const decode = real.decode;

pub fn encode(input: []const u8, out: []u8) error{NoSpaceLeft}![]u8 {
    var len: usize = 0;
    for (input) |c| {
        if (c == ' ') {
            if (len == out.len) return error.NoSpaceLeft;
            out[len] = ' ';
            len += 1;
        } else {
            len += (try real.encode(&.{c}, out[len..])).len;
        }
    }
    return out[0..len];
}
