/// Returns the little-endian bytes of `value`.
pub fn writeLittle(value: u32) [4]u8 {
    _ = value;
    @panic("TODO");
}

/// Returns the `u32` encoded big-endian in `bytes`.
pub fn readBig(bytes: *const [4]u8) u32 {
    _ = bytes;
    @panic("TODO");
}

/// Returns a pointer to the bytes of the variable `value` points to, in memory order.
pub fn byteView(value: *const u32) *const [4]u8 {
    _ = value;
    @panic("TODO");
}

/// Returns whether the target stores the least significant byte first.
pub fn isLittleEndian() bool {
    @panic("TODO");
}

/// Returns the `index`-th native-endian `u32` stored in `bytes`.
pub fn wordAt(bytes: *align(4) const [8]u8, index: u1) u32 {
    _ = bytes;
    _ = index;
    @panic("TODO");
}

/// Writes `value` into `bytes` in native byte order.
pub fn storeFloat(bytes: *align(4) [4]u8, value: f32) void {
    _ = bytes;
    _ = value;
    @panic("TODO");
}
