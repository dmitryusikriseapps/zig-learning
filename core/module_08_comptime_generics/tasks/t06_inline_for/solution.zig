/// Returns the bit size of the first type in `i8`, `i16`, `i32`, `i64` that can hold `value`.
pub fn smallestSignedBits(value: i64) u7 {
    _ = value;
    @panic("TODO");
}

/// Returns the largest element of a non-empty tuple of integers.
pub fn maxOfAll(values: anytype) i64 {
    _ = values;
    @panic("TODO");
}

/// Applies each function in the tuple `functions` from first to last, starting with `input`.
pub fn compose(functions: anytype, input: i32) i32 {
    _ = functions;
    _ = input;
    @panic("TODO");
}

/// Copies every string in the tuple `parts` into `buffer` and returns the written prefix.
pub fn concatAll(buffer: []u8, parts: anytype) error{NoSpaceLeft}![]u8 {
    _ = buffer;
    _ = parts;
    @panic("TODO");
}
