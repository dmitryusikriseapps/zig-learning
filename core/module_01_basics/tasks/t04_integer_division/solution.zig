/// Returns `a / b` rounded toward zero.
pub fn divideTrunc(a: i32, b: i32) i32 {
    return @divTrunc(a, b);
}

/// Returns `a / b` rounded toward negative infinity.
pub fn divideFloor(a: i32, b: i32) i32 {
    return @divFloor(a, b);
}

/// Returns `a / b` rounded toward positive infinity.
pub fn divideCeil(a: i32, b: i32) i32 {
    return @divCeil(a, b);
}

/// Returns the remainder of `divideTrunc(a, b)`; a non-zero result has the sign of `a`.
pub fn remainder(a: i32, b: i32) i32 {
    return @rem(a, b);
}

/// Returns the remainder of `divideFloor(a, b)`; a non-zero result has the sign of `b`.
pub fn modulo(a: i32, b: i32) i32 {
    return @mod(a, b);
}

/// Returns the number of `page_size`-byte pages needed to hold `bytes` bytes.
pub fn pagesNeeded(bytes: u64, page_size: u64) u64 {
    return @divCeil(bytes, page_size);
}
