const std = @import("std");

const Smith = std.testing.Smith;

/// Errors of `Codec.decode`.
pub const DecodeError = error{ InvalidEncoding, NoSpaceLeft };

/// A run-length codec: the encoding is a list of `(count, byte)` pairs with `count` from 1 to 255.
pub const Codec = struct {
    /// Writes the encoding of `input` to the start of `out` and returns it. Callers guarantee `out.len >= 2 * input.len`.
    encode: *const fn (input: []const u8, out: []u8) []u8,
    /// Writes the bytes that `encoded` describes to the start of `out` and returns them.
    decode: *const fn (encoded: []const u8, out: []u8) DecodeError![]u8,
};

/// The size of every buffer that `generate` fills in the properties.
pub const max_input = 1024;

/// Fills the start of `buffer` with runs drawn from `smith` and returns the filled part.
pub fn generate(smith: *Smith, buffer: []u8) []u8 {
    _ = smith;
    _ = buffer;
    @panic("TODO");
}

/// Fails with `error.RoundTripMismatch` unless decoding the encoding of a generated input gives the input back.
pub fn roundTrip(codec: Codec, smith: *Smith) anyerror!void {
    _ = codec;
    _ = smith;
    @panic("TODO");
}

/// Fails with `error.NotCanonical` unless the encoding of a generated input uses maximal runs.
pub fn canonical(codec: Codec, smith: *Smith) anyerror!void {
    _ = codec;
    _ = smith;
    @panic("TODO");
}

/// Fails with `error.ConcatenationMismatch` unless decoding two concatenated encodings gives the concatenated inputs.
pub fn concatenation(codec: Codec, smith: *Smith) anyerror!void {
    _ = codec;
    _ = smith;
    @panic("TODO");
}
