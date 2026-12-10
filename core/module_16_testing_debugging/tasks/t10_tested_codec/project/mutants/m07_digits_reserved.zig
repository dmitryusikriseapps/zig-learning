//! Mutant: isUnreserved rejects digits.

const std = @import("std");
const real = @import("real");

pub const encodedLen = real.encodedLen;
pub const encode = real.encode;
pub const decode = real.decode;

pub fn isUnreserved(c: u8) bool {
    return real.isUnreserved(c) and !std.ascii.isDigit(c);
}
