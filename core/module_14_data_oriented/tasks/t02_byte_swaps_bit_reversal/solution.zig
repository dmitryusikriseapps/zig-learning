/// Returns `value` with its bytes in big-endian order, whatever the target's byte order is.
pub fn toBig(comptime T: type, value: T) T {
    _ = value;
    @panic("TODO");
}

/// Reverses the byte order of every element of `values` in place.
pub fn swapAll(comptime T: type, values: []T) void {
    _ = values;
    @panic("TODO");
}

/// Returns `value` with every byte's bit order reversed and the byte order unchanged.
pub fn mirrorBytes(value: u32) u32 {
    _ = value;
    @panic("TODO");
}

/// Returns whether the 16 bits of `value` read the same in both directions.
pub fn isBitPalindrome(value: u16) bool {
    _ = value;
    @panic("TODO");
}

/// Returns the lowest `count` bits of `value` in reverse order; all other bits are `0`.
pub fn reverseLowBits(value: u32, count: u6) u32 {
    _ = value;
    _ = count;
    @panic("TODO");
}

/// Moves every item to the index whose bits are the reverse of its own index.
pub fn bitReversalPermute(items: []u32) error{NotPowerOfTwo}!void {
    _ = items;
    @panic("TODO");
}
