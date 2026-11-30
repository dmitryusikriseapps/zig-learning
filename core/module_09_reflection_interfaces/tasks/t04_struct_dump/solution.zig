/// Errors returned by `dump`.
pub const DumpError = error{NoSpaceLeft};

/// Returns the name of field number `index` of the struct `T`, or `null` when `index` is out of range.
pub fn fieldNameAt(comptime T: type, index: usize) ?[]const u8 {
    _ = T;
    _ = index;
    @panic("TODO");
}

/// Writes every field of the struct `value` as `name=value`, separated by single spaces, into `buffer`
/// and returns the written part of `buffer`.
pub fn dump(value: anytype, buffer: []u8) DumpError![]u8 {
    _ = value;
    _ = buffer;
    @panic("TODO");
}
