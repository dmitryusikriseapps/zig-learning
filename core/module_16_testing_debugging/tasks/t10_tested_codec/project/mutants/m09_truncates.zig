//! Mutant: encode returns the encoding of the longest prefix that fits instead of error.NoSpaceLeft.

const std = @import("std");
const real = @import("real");

pub const isUnreserved = real.isUnreserved;
pub const encodedLen = real.encodedLen;
pub const decode = real.decode;

pub fn encode(input: []const u8, out: []u8) error{NoSpaceLeft}![]u8 {
    return real.encode(input, out) catch {
        var n = input.len;
        while (n > 0 and real.encodedLen(input[0..n]) > out.len) n -= 1;
        return real.encode(input[0..n], out);
    };
}
