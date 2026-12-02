const math = @import("std").math;

/// Returns the largest `u3` value.
pub fn maxU3() u3 {
    return math.maxInt(u3);
}

/// Returns the smallest `i7` value.
pub fn minI7() i7 {
    return math.minInt(i7);
}

/// Returns the largest `u48` value.
pub fn maxU48() u48 {
    return math.maxInt(u48);
}

/// Returns the smallest `i64` value.
pub fn minI64() i64 {
    return math.minInt(i64);
}

/// Returns the number of bytes a `u24` occupies in memory.
pub fn byteSizeOfU24() usize {
    return @sizeOf(u24);
}

/// Returns the number of bits of a `u24`.
pub fn bitSizeOfU24() usize {
    return @bitSizeOf(u24);
}
