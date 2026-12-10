//! Mutant: encode escapes ~ as %7E, although it is unreserved.

const std = @import("std");
const real = @import("real");

pub const isUnreserved = real.isUnreserved;
pub const encodedLen = real.encodedLen;
pub const decode = real.decode;

pub fn encode(input: []const u8, out: []u8) error{NoSpaceLeft}![]u8 {
    var len: usize = 0;
    for (input) |c| {
        if (c == '~') {
            if (out.len - len < 3) return error.NoSpaceLeft;
            @memcpy(out[len..][0..3], "%7E");
            len += 3;
        } else {
            len += (try real.encode(&.{c}, out[len..])).len;
        }
    }
    return out[0..len];
}
