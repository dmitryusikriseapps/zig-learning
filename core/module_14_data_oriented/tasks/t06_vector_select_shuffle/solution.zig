/// Sets every byte that is at least `level` to `255` and every other byte to `0`, in place.
pub fn threshold(pixels: []u8, level: u8) void {
    _ = pixels;
    _ = level;
    @panic("TODO");
}

/// Limits every element of `values` to `low...high` in place.
pub fn clampAll(values: []i32, low: i32, high: i32) void {
    _ = values;
    _ = low;
    _ = high;
    @panic("TODO");
}

/// Writes `|a[i] - b[i]|` into `out[i]` for every index.
pub fn absDiff(a: []const u8, b: []const u8, out: []u8) error{LengthMismatch}!void {
    _ = a;
    _ = b;
    _ = out;
    @panic("TODO");
}

/// Returns the elements of `v` in reverse order.
pub fn reverse4(v: @Vector(4, u32)) @Vector(4, u32) {
    _ = v;
    @panic("TODO");
}

/// Returns `a[0], b[0], a[1], b[1], a[2], b[2], a[3], b[3]`.
pub fn interleave(a: @Vector(4, u16), b: @Vector(4, u16)) @Vector(8, u16) {
    _ = a;
    _ = b;
    @panic("TODO");
}

/// Returns `v` rotated so that element `i` of the result is element `(i + n) % 8` of `v`.
pub fn rotateLeft(v: @Vector(8, u8), comptime n: u3) @Vector(8, u8) {
    _ = v;
    _ = n;
    @panic("TODO");
}

/// Swaps the first and third byte of every 4-byte pixel in place.
pub fn swapRedBlue(pixels: [][4]u8) void {
    _ = pixels;
    @panic("TODO");
}
