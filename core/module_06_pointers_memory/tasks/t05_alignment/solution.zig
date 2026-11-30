/// Returns the alignments of `u8`, `u16`, `u32` and `u64`, in that order.
pub fn naturalAlignments() [4]usize {
    @panic("TODO");
}

/// Returns the smallest multiple of `alignment` that is greater than or equal to `address`.
pub fn alignUp(address: usize, alignment: usize) usize {
    _ = address;
    _ = alignment;
    @panic("TODO");
}

/// Returns the number of bytes to add to `address` to reach `alignUp(address, alignment)`.
pub fn paddingFor(address: usize, alignment: usize) usize {
    _ = address;
    _ = alignment;
    @panic("TODO");
}

/// Returns whether the address of `ptr` is a multiple of `alignment`.
pub fn isAddressAligned(ptr: *const u8, alignment: usize) bool {
    _ = ptr;
    _ = alignment;
    @panic("TODO");
}

/// Returns the index of the first element whose address is a multiple of `alignment`, or `bytes.len`.
pub fn firstAlignedIndex(bytes: []const u8, alignment: usize) usize {
    _ = bytes;
    _ = alignment;
    @panic("TODO");
}
