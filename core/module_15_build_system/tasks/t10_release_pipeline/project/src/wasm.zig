//! WebAssembly exports of the calculator. The host writes an expression into the buffer returned by
//! `calc_input` and calls `calc_eval` with its length.

const std = @import("std");
const calc = @import("calc");

var input: [256]u8 = undefined;

/// Returns the address of the 256-byte input buffer.
export fn calc_input() [*]u8 {
    return &input;
}

/// Evaluates the first `len` bytes of the input buffer; returns the smallest `i64` on errors.
export fn calc_eval(len: usize) i64 {
    if (len > input.len) return std.math.minInt(i64);
    return calc.evaluate(input[0..len]) catch std.math.minInt(i64);
}
