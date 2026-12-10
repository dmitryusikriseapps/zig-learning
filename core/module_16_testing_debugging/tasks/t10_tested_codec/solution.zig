const std = @import("std");

/// Returns whether `c` is an unreserved byte: an ASCII letter or digit, `-`, `.`, `_` or `~`.
pub fn isUnreserved(c: u8) bool {
    _ = c;
    @panic("TODO");
}

/// Returns the length of the percent-encoding of `input`.
pub fn encodedLen(input: []const u8) usize {
    _ = input;
    @panic("TODO");
}

/// Writes the percent-encoding of `input` to `out` and returns it.
pub fn encode(input: []const u8, out: []u8) error{NoSpaceLeft}![]u8 {
    _ = input;
    _ = out;
    @panic("TODO");
}

/// Writes the bytes that the percent-encoded `input` stands for to `out` and returns them. Callers guarantee `out.len >= input.len`.
pub fn decode(input: []const u8, out: []u8) error{InvalidEscape}![]u8 {
    _ = input;
    _ = out;
    @panic("TODO");
}
