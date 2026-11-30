/// Returns the sum of the `len` items starting at `ptr`.
pub fn sumMany(ptr: [*]const u32, len: usize) u64 {
    _ = ptr;
    _ = len;
    @panic("TODO");
}

/// Writes `value` into the `len` items starting at `ptr`.
pub fn fillMany(ptr: [*]u8, len: usize, value: u8) void {
    _ = ptr;
    _ = len;
    _ = value;
    @panic("TODO");
}

/// Reverses the order of the `len` items starting at `ptr` in place.
pub fn reverseMany(ptr: [*]i32, len: usize) void {
    _ = ptr;
    _ = len;
    @panic("TODO");
}

/// Returns the pointer to the item `offset` items after `ptr`.
pub fn advance(ptr: [*]const u16, offset: usize) [*]const u16 {
    _ = ptr;
    _ = offset;
    @panic("TODO");
}

/// Returns the number of items from `start` to `end`.
pub fn distance(start: [*]const u16, end: [*]const u16) usize {
    _ = start;
    _ = end;
    @panic("TODO");
}

/// Returns the slice of the `len` items starting at `ptr`.
pub fn toSlice(ptr: [*]const u8, len: usize) []const u8 {
    _ = ptr;
    _ = len;
    @panic("TODO");
}
