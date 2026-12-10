//! Mutant: encode writes lowercase hex digits, e.g. %2f instead of %2F.

const std = @import("std");
const real = @import("real");

pub const isUnreserved = real.isUnreserved;
pub const encodedLen = real.encodedLen;
pub const decode = real.decode;

pub fn encode(input: []const u8, out: []u8) error{NoSpaceLeft}![]u8 {
    const encoded = try real.encode(input, out);
    var i: usize = 0;
    while (i < encoded.len) : (i += 1) {
        if (encoded[i] != '%') continue;
        encoded[i + 1] = std.ascii.toLower(encoded[i + 1]);
        encoded[i + 2] = std.ascii.toLower(encoded[i + 2]);
        i += 2;
    }
    return encoded;
}
