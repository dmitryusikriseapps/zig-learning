/// Returns the number of bytes before the terminating `0`.
pub fn cStringLength(ptr: [*:0]const u8) usize {
    _ = ptr;
    @panic("TODO");
}

/// Returns a zero-terminated slice over the same bytes as `ptr`, without copying.
pub fn toSlice(ptr: [*:0]const u8) [:0]const u8 {
    _ = ptr;
    @panic("TODO");
}

/// Returns the sum of the lengths of all `strings`.
pub fn totalLength(strings: []const [*:0]const u8) usize {
    _ = strings;
    @panic("TODO");
}

/// Returns the part of `buffer` before its first `0` byte, or all of `buffer` when it contains no `0`.
pub fn beforeTerminator(buffer: []const u8) []const u8 {
    _ = buffer;
    @panic("TODO");
}

/// Copies `source` into `out` followed by a `0` byte and returns the copy as a zero-terminated slice.
pub fn copyZ(source: []const u8, out: []u8) error{NoSpaceLeft}![:0]u8 {
    _ = source;
    _ = out;
    @panic("TODO");
}
